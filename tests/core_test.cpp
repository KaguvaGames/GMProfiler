// Tests the C++ part without GameMaker.
//   core_test                       everything that needs no viewer
//   core_test live <port> <seconds> [network]   a made-up game for tracy-capture (tests/live.sh)
//   core_test cost                  how long a zone takes
#include "profiler.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <thread>

using namespace gmprofiler;

static int gPassed = 0, gFailed = 0;
static void ok(bool good, const char* what)
{
    good ? ++gPassed : ++gFailed;
    if (!good) std::printf("FAILED %s\n", what);
}
static void nap(double ms) { std::this_thread::sleep_for(std::chrono::microseconds(int(ms * 1000))); }
static void work(double ms)
{
    const auto t = now_ns() + std::int64_t(ms * 1e6);
    while (now_ns() < t) {}
}
static bool has(const std::string& text, const char* part) { return text.find(part) != std::string::npos; }
static int count(const std::string& text, const std::string& part)
{
    int n = 0;
    for (std::size_t at = 0; (at = text.find(part, at)) != std::string::npos; at += part.size()) ++n;
    return n;
}
static std::string built(Profiler& p)
{
    std::string all;
    const int n = p.record_build("test");
    for (int i = 0; i < n; ++i) all += p.record_part(i);
    return all;
}

static void test_off()
{
    auto owned = std::make_unique<Profiler>();
    Profiler& p = *owned;
    ok(!p.active(), "starts off");
    ok(p.begin("a") == 1 && p.begin("b") == 2, "handles count while off");
    ok(!p.text("x") && !p.value(1) && !p.colour(1), "nothing to write on while off");
    ok(p.end() && p.end() && !p.end(), "ends while off");
    for (int i = 0; i < 1000; ++i) p.begin("deep");
    p.frame();
    ok(p.depth() == 0, "the frame closes all");
    ok(p.problems() == "[]", "no complaints while off");
    ok(!link_started() && !link_connected() && link_port() == 0, "no port");
}

static void test_stats()
{
    auto owned = std::make_unique<Profiler>();
    Profiler& p = *owned;
    p.define("Wait", 0x808080, "", true);
    p.define("Enemies", 0xff8800, "AI", false);
    p.begin("early");
    p.stats(true);
    ok(p.end(), "a zone from before");
    p.end();
    p.frame();
    ok(p.problems() == "[]", "switching on inside a zone is no mistake");
    for (int i = 0; i < 80; ++i)
    {
        p.begin("Enemies");
        work(2);
        p.begin("Path");
        work(3);
        p.end();
        p.begin("Path");
        work(1);
        p.end();
        p.end();
        p.begin("Wait");
        work(i == 60 ? 30 : 10);
        p.end();
        p.frame();
    }
    const double e = p.zone_ms("Enemies"), path = p.zone_ms("Path");
    ok(e >= 6 && e < 9, "time of a zone");
    ok(path >= 4 && path < 6, "time of a zone that ran twice");
    ok(p.zone_ms("never") == 0, "unknown zone");
    ok(p.frame_ms() >= 16 && p.busy_ms() >= 6 && p.busy_ms() < 9, "waiting is not work");
    const std::string z = p.zones_json(10);
    ok(has(z, "\"name\":\"Path\"") && has(z, "\"calls\":2.000") && has(z, "\"group\":\"AI\"") && has(z, "\"idle\":true"), "list of zones");
    ok(z.find("Wait") < z.find("Path") && z.find("Path") < z.find("Enemies"), "sorted by own time");
    ok(count(p.zones_json(1), "name") == 1 && p.zones_json(0) == "[]", "as many as wanted");
    const std::string f = p.frame_json(0);
    ok(count(f, "\"name\"") == 4 && has(f, "\"level\":1"), "timeline of the last frame");
    ok(has(p.frame_json(1), "\"spans\":[{"), "slowest frame");
    // inside itself
    p.begin("R"); work(1); p.begin("R"); work(1); p.end(); p.end();
    p.frame();
    ok(p.zone_ms("R") >= 2 && p.zone_ms("R") < 2.9, "a zone inside itself counts once");
    p.frame();
    ok(p.zone_ms("R") == 0, "not in this frame");
    // left open
    const int h = p.begin("outer");
    p.begin("forgotten");
    ok(p.end_at(h) && p.depth() == 0, "end_at closes what is inside");
    ok(!p.end_at(h) && !p.end_at(0) && !p.end_at(-3) && !p.end_at(99), "end_at with a bad handle");
    p.begin("lost");
    p.frame();
    p.end();
    const std::string w = p.problems();
    ok(has(w, "forgotten") && has(w, "lost") && has(w, "without") && count(w, "\"count\":1") == 3, "problems are named");
    ok(p.problems() == "[]", "and forgotten");
    for (int i = 0; i < 300; ++i) p.begin("deep");
    for (int i = 0; i < 300; ++i) ok(p.end(), "deep end");
    ok(has(p.problems(), "256"), "too deep");
    p.frame();
    p.stats(false);
    ok(!p.active() && p.zones_json(10) == "[]" && p.frame_ms() == 0, "off again");
}

static void test_record()
{
    auto owned = std::make_unique<Profiler>();
    Profiler& p = *owned;
    ok(!p.record_start(0) && !p.record_start(-1) && !p.record_start(1e9) && !p.record_start(std::nan("")), "bad length");
    ok(p.record_build("x") == 0 && p.record_part(0).empty(), "nothing recorded");
    p.begin("before");
    ok(p.record_start(10) && p.recording(), "start");
    p.end();
    ok(p.begin_at("obj_a_Step_0", "obj_a/Step_0", 12) == 1, "place");
    p.text("wave \"3\"\n\xF0\x9F\x98\x80\xC3\xA9\xFF");
    p.value(7);
    p.value(-2.5);
    p.value(std::numeric_limits<double>::infinity());
    p.end();
    ok(p.plot("fps", 59.5) && !p.plot("", 1) && !p.plot("nan", std::nan("")), "plots");
    p.message("Boss \\ arrives", 0xff0000, 2);
    p.frame_named("Physics");
    p.frame();
    p.begin("open at the end");
    p.record_stop();
    p.end();
    const std::string j = built(p);
    ok(count(j, "\"ph\":\"B\"") == 2 && count(j, "\"ph\":\"E\"") == 2, "as many ends as beginnings");
    ok(!has(j, "before"), "zones from before the start are left out");
    ok(has(j, "\"loc\":\"obj_a/Step_0:12\""), "place in the file");
    ok(has(j, "wave \\\"3\\\"\\u000a\\ud83d\\ude00\\u00e9?\\u000a7\\u000a-2.5\\u000ainfinity"), "texts");
    ok(has(j, "\"args\":{\"fps\":59.5}") && has(j, "Boss \\\\ arrives") && has(j, "Physics") && count(j, "\"frame\"") == 2, "plots, messages, frames");
    if (std::FILE* f = std::fopen("core_test.json", "wb"))
    {
        std::fwrite(j.data(), 1, j.size(), f);
        std::fclose(f);
    }
    // old frames go
    p.record_start(0.05);
    for (int i = 0; i < 30; ++i) { p.begin("z"); nap(5); p.end(); p.frame(); }
    ok(p.record_seconds() > 0.04 && p.record_seconds() < 0.12, "keeps the last part only");
    p.record_clear();
    ok(p.record_seconds() == 0 && !p.recording(), "clear");
    // no frames at all
    p.record_start(5);
    for (std::size_t i = 0; i < kMaxRecorded + 10; ++i) p.plot("x", 1);
    ok(!p.recording() && has(p.problems(), "full"), "a recording has an end");
    p.record_clear();
}

static void test_names()
{
    const char* names[][2] = {{"gml_Script_find@anon@1018@DemoSwarmPage@scr_pf_pages", "find (DemoSwarmPage)"}, {"gml_Script_pf_macro", "pf_macro"},
        {"gml_Object_obj_enemy_Step_0", "obj_enemy_Step_0"}, {"anon@52@scr_a", "anon (scr_a)"}, {"", ""}, {"@@", ""}, {"gml_Script_", "gml_Script_"},
        {"a@", "a"}, {"plain name", "plain name"}, {"f@anon@1@g@anon@2@h", "f (g)"}};
    for (const auto& n : names) ok(short_function(n[0]) == n[1], n[0]);
    auto owned = std::make_unique<Profiler>();
    Profiler& p = *owned;
    p.stats(true);
    for (int i = 0; i < kMaxNames + 100; ++i) { p.begin("zone " + std::to_string(i)); p.end(); }
    ok(has(p.problems(), "20000"), "too many names");
    ok(!p.define("", 1, "", false) && !p.define("one more", 1, "", false), "define what can't be");
    p.frame();
    p.begin(std::string(5000, 'x'));
    ok(p.text(std::string(100000, 'y')), "long texts are cut");
    p.end();
    p.begin("");
    p.end();
    p.begin_at("", "", -5);
    p.end();
    std::string out;
    json_text(out, std::string_view("a\0b\xE2\x82", 5));
    ok(out == "\"a\\u0000b??\"", "broken letters");
    ok(!p.plot_config("p", 9, false, false, 0) && !p.plot_config("", 0, false, false, 0) && p.plot_config("p", 1, true, false, 0), "plot styles");
    ok(process_memory() > 1e5, "memory");
    p.reset();
}

static void test_link()
{
    auto owned = std::make_unique<Profiler>();
    Profiler& p = *owned;
    p.plot_config("fps", 0, false, true, 0xff);
    p.info("before the start");
    for (int round = 0; round < 5; ++round)
    {
        p.start(false, 0);
        p.start(true, 1);
        for (int i = 0; i < 500 && link_listening() == 0; ++i) nap(10);
        ok(link_listening() == 1 && link_port() >= 8086 && link_port() < 8106, "port");
        ok(!link_connected() && !p.active(), "nobody there");
        p.begin("z"); p.end(); p.plot("fps", 1); p.message("m", 0, 0); p.frame();
        p.stop();
        p.stop();
        ok(!link_started() && link_listening() == -1 && link_port() == 0, "closed");
    }
}

static int live(int port, double seconds, bool network)
{
    static Profiler p;
    p.define("Wait", 0x606060, "", true);
    p.define("Enemies", 0xff8800, "AI", false);
    p.plot_config("memory", 1, false, true, 0x3366ff);
    p.info("GMProfiler core test");
    const auto asked = now_ns();
    p.start(network, port);
    const auto started = now_ns();
    for (int i = 0; i < 5000 && link_listening() == 0; ++i) nap(1);
    std::printf("port %d\nstart took %.1f ms, then %.1f ms until it was open\n", link_port(), double(started - asked) / 1e6, double(now_ns() - started) / 1e6);
    std::fflush(stdout);
    const auto until = now_ns() + std::int64_t(seconds * 1e9);
    int frames = 0, seen = 0;
    static std::uint32_t picture[64 * 36];
    while (now_ns() < until)
    {
        const bool there = link_connected();
        seen += there;
        p.begin("Enemies");
        p.value(frames);
        p.text("text \xC3\xA9");
        p.begin_at("gml_Object_obj_enemy_Step_0", "obj_enemy/Step_0", 7);
        work(1);
        p.colour(0x00ff00);
        p.end();
        p.end();
        if (frames == 50) p.define("Enemies", 0x0000ff, "AI", false);
        p.begin("Wait");
        nap(8);
        p.end();
        if (frames % 10 == 3) p.begin("left open");
        p.plot("wave", std::sin(frames * 0.1));
        p.plot("memory", process_memory());
        if (frames % 20 == 0) p.message("message " + std::to_string(frames), 0xffff00, 3);
        if (frames % 30 == 0) p.frame_named("Physics");
        for (auto& c : picture) c = 0xff000000u + std::uint32_t(frames * 5);
        if (there && frames % 5 == 0) link_image(picture, 64, 36, false);
        p.frame();
        ++frames;
    }
    p.stop();
    std::printf("frames %d, with a viewer %d\n", frames, seen);
    // and once more, in the same program
    p.start(network, port);
    for (int i = 0; i < 500 && link_listening() == 0; ++i) nap(10);
    std::printf("again: port %d\n", link_port());
    std::fflush(stdout);
    const auto again = now_ns() + std::int64_t(seconds * 1e9);
    while (now_ns() < again)
    {
        p.begin("Second round");
        nap(5);
        p.end();
        p.frame();
    }
    p.stop();
    std::printf("done\n");
    return 0;
}

static void cost()
{
    static Profiler p;
    auto run = [](const char* what) {
        double best = 1e9;
        for (int r = 0; r < 20; ++r)
        {
            const auto t = now_ns();
            for (int i = 0; i < 2000; ++i) { p.begin("Enemies"); p.end(); }
            best = std::min(best, double(now_ns() - t) / 2000);
            p.frame();
        }
        std::printf("%s: %.1f ns a zone\n", what, best);
    };
    run("off");
    p.start(false, 0);
    nap(300);
    run("port open, nobody there");
    p.stop();
    p.stats(true);
    run("statistics");
    p.record_start(1);
    run("statistics and recording");
}

int main(int argc, char** argv)
{
    if (argc > 3 && !std::strcmp(argv[1], "live")) return live(std::atoi(argv[2]), std::atof(argv[3]), argc > 4);
    if (argc > 1 && !std::strcmp(argv[1], "cost")) { cost(); return 0; }
    test_off();
    test_stats();
    test_record();
    test_names();
    test_link();
    std::printf("%d passed, %d failed\nRESULT=%s\n", gPassed, gFailed, gFailed ? "FAIL" : "PASS");
    return gFailed != 0;
}
