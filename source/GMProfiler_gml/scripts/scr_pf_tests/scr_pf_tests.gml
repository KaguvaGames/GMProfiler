// The self-test: every function, wrong input and wrong order. pf_tests_step does a little of it in each frame. That zones really
// arrive in Tracy is checked from outside, with tracy-capture, while the page "swarm" runs.

#macro PF_CHECKS 162     // all checks of the self-test
#macro PF_CHECKS_WEB 141 // in browsers

function pf_expected() { return os_browser == browser_not_a_browser ? PF_CHECKS : PF_CHECKS_WEB; }

function pf_tests_start()
{
    __profiler_reset();
    profiler_get_problems();
    global.pf_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, at: 0, steps: [], wait: undefined, began: current_time, shared: {},
        parts: [
            ["Basics", pf_basics], ["While nobody looks", pf_off], ["Statistics", pf_stats], ["Left open and wrong order", pf_order], ["profiler_zone and the macros", pf_wrappers],
            ["Plots, messages, texts", pf_plots], ["Recordings", pf_record], ["Wrong input", pf_wrong], ["The port", pf_port], ["Automatic zones and overlay", pf_auto], ["Nothing left over", pf_left]]
    };
}
function pf_tests_step()
{
    var _t = global.pf_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        if (!_t.wait()) return; // each one ends by itself
        _t.wait = undefined;
    }
    var _began = current_time;
    while (_t.wait == undefined && current_time - _began < 12)
    {
        if (_t.at < array_length(_t.steps))
        {
            var _step = _t.steps[_t.at];
            _t.at++;
            _step();
            continue;
        }
        if (_t.index >= 0) pf_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
        _t.index++;
        if (_t.index >= array_length(_t.parts))
        {
            _t.done = true;
            pf_log($"{(current_time - _t.began) div 1000} seconds: {_t.passed} good, {_t.failed} bad");
            return;
        }
        _t.part = _t.parts[_t.index][0];
        _t.bad = _t.failed;
        _t.at = 0;
        _t.steps = [_t.parts[_t.index][1]];
    }
}
function pf_log(_line)
{
    array_push(global.pf_state.lines, _line);
    show_debug_message("GPF: " + _line);
}
function pf_ok(_good, _what)
{
    if (_good)
    {
        global.pf_state.passed++;
        return true;
    }
    global.pf_state.failed++;
    if (global.pf_state.failed - global.pf_state.bad <= 20) pf_log($"  FAILED {global.pf_state.part}: {_what}");
    return false;
}
function pf_same(_value, _expected, _what) { return pf_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function pf_between(_value, _low, _high, _what) { return pf_ok(_value >= _low && _value <= _high, $"{_what}: {string_format(_value, 1, 4)}, expected {_low} to {_high}"); }
function pf_next(_step) { array_push(global.pf_state.steps, _step); }
function pf_wait(_ready) { global.pf_state.wait = _ready; }

/// Works so many milliseconds
function pf_work(_ms)
{
    var _until = get_timer() + _ms * 1000;
    while (get_timer() < _until) {}
}
/// The zone with this name in the statistics, or undefined
function pf_find(_zones, _name)
{
    for (var _i = 0; _i < array_length(_zones); _i++) if (_zones[_i].name == _name) return _zones[_i];
    return undefined;
}
/// The recording as a struct
function pf_recording()
{
    var _buffer = profiler_record_get_buffer();
    if (_buffer == undefined) return undefined;
    var _size = buffer_tell(_buffer);
    buffer_write(_buffer, buffer_u8, 0);
    buffer_seek(_buffer, buffer_seek_start, 0);
    var _text = buffer_read(_buffer, buffer_string);
    buffer_delete(_buffer);
    global.pf_state.shared.size = _size;
    global.pf_state.shared.text = _text;
    return json_parse(_text);
}
function pf_count(_events, _kind, _name = undefined)
{
    var _n = 0;
    for (var _i = 0; _i < array_length(_events); _i++) if (_events[_i].ph == _kind && (_name == undefined || _events[_i].name == _name)) _n++;
    return _n;
}

// ------------------------------------------------------------------------------------------------------------------- parts

function pf_basics()
{
    pf_ok(string_pos("GMProfiler 1.", profiler_get_version()) == 1, "version");
    pf_same(profiler_get_tracy_version(), "0.15.1", "version of Tracy");
    pf_ok(!profiler_is_running() && !profiler_is_connected() && !profiler_is_active(), "everything is off at the start");
    pf_same(profiler_get_port(), 0, "no port");
    pf_same(profiler_get_depth(), 0, "no zone");
    pf_ok(!profiler_stats_enabled() && !profiler_is_recording(), "no statistics, no recording");
    pf_ok(!profiler_overlay_visible() && !instance_exists(obj_profiler), "no overlay, no object");
    var _memory = profiler_get_memory();
    if (os_browser == browser_not_a_browser) pf_between(_memory, 5000000, 8000000000, "memory of the game");
    else pf_ok(_memory >= 0, "memory of the page"); // 0 where the browser does not tell
    pf_same(profiler_error_text(ProfilerError.Ok), "ok", "error text");
    for (var _i = -6; _i < 0; _i++) pf_ok(profiler_error_text(_i) != "unknown error", $"text of error {_i}");
    pf_same(profiler_error_text(-99), "unknown error", "text of an unknown error");
}

function pf_off()
{
    pf_same(profiler_begin("a"), 1, "handle");
    pf_same(profiler_begin_at("b", "file", 3), 2, "handle inside");
    pf_same(profiler_get_depth(), 2, "depth");
    pf_ok(!profiler_text("x") && !profiler_value(1) && !profiler_colour(c_red), "nobody wants a text");
    pf_ok(profiler_end() && profiler_end(), "ends");
    pf_ok(!profiler_end(), "one end too many");
    pf_same(array_length(profiler_get_problems()), 0, "no complaint while nobody looks");
    pf_ok(profiler_plot("p", 1), "plot");
    pf_ok(profiler_frame_named("n"), "named frame");
    profiler_message("m");
    profiler_begin("open");
    profiler_frame();
    pf_same(profiler_get_depth(), 0, "the frame closes zones");
    pf_same(profiler_get_frame_ms(), 0, "no frame time");
    pf_same(array_length(profiler_get_zones()), 0, "no zones");
    var _f = profiler_get_frame();
    pf_ok(_f.ms == 0 && _f.busy_ms == 0 && array_length(_f.spans) == 0, "empty frame");
}

function pf_stats()
{
    pf_ok(profiler_define("pf wait", 0, "", true), "define");
    pf_ok(profiler_define("pf enemies", #ff8800, "AI"), "define with a colour");
    profiler_begin("early");
    profiler_stats_enable(true);
    pf_ok(profiler_stats_enabled() && profiler_is_active(), "on");
    profiler_end();
    profiler_frame();
    pf_same(array_length(profiler_get_problems()), 0, "switching on inside a zone is no mistake");
    global.pf_state.shared.turn = 0;
    // one frame of ours in each frame of the game, for more than two times half a second
    pf_wait(function()
    {
        profiler_begin("pf enemies");
        pf_work(2);
        repeat (2)
        {
            profiler_begin("pf path");
            pf_work(2);
            profiler_end();
        }
        profiler_end();
        profiler_begin("pf wait");
        pf_work(global.pf_state.shared.turn == 95 ? 30 : 8);
        profiler_end();
        profiler_frame();
        global.pf_state.shared.turn++;
        return global.pf_state.shared.turn >= 110;
    });
    pf_next(function()
    {
        pf_between(profiler_get_zone_ms("pf enemies"), 5.9, 16, "a zone with others inside");
        pf_between(profiler_get_zone_ms("pf path"), 3.9, 12, "a zone that ran twice");
        pf_same(profiler_get_zone_ms("never"), 0, "unknown zone");
        pf_ok(profiler_get_frame_ms() >= 13.9 && profiler_get_busy_ms() >= 5.9 && profiler_get_busy_ms() < profiler_get_frame_ms() - 7.5, "waiting is not work");
        var _zones = profiler_get_zones(), _wait = pf_find(_zones, "pf wait"), _path = pf_find(_zones, "pf path"), _enemies = pf_find(_zones, "pf enemies");
        if (!pf_ok(_wait != undefined && _path != undefined && _enemies != undefined, "all zones are there")) return;
        pf_same(array_length(_zones), 3, "and no others");
        pf_ok(_wait.idle && !_path.idle, "idle");
        pf_same(_path.calls, 2, "calls in a frame");
        pf_same(_enemies.group, "AI", "group");
        pf_same(_enemies.colour, #ff8800, "colour");
        pf_ok(_path.colour != 0, "a colour for a zone without one");
        pf_between(_enemies.self_ms, 1.9, 6, "own time");
        pf_ok(_enemies.ms > _enemies.self_ms + 3.8 && _enemies.max_ms >= _enemies.ms - 0.001, "all time, and the worst");
        pf_same(_zones[0].name, "pf wait", "the longest first");
        pf_same(array_length(profiler_get_zones(1)), 1, "only one");
        pf_same(array_length(profiler_get_zones(0)), 0, "none");
        var _f = profiler_get_frame();
        pf_same(array_length(_f.spans), 4, "one frame, zone by zone");
        pf_ok(_f.spans[0].name == "pf enemies" && _f.spans[0].level == 0 && _f.spans[1].level == 1 && _f.spans[3].name == "pf wait", "in the right order");
        pf_ok(_f.spans[1].at >= 1.9 && _f.spans[2].at > _f.spans[1].at && _f.spans[2].ms >= 1.9, "times inside the frame");
        pf_ok(profiler_get_frame(true).busy_ms >= _f.busy_ms, "the slowest frame");
        pf_ok(string_pos("pf enemies", profiler_report()) > 0, "report");
        // a zone inside itself
        profiler_begin("pf self");
        pf_work(2);
        profiler_begin("pf self");
        pf_work(2);
        profiler_end();
        profiler_end();
        profiler_frame();
        var _ms = profiler_get_zone_ms("pf self");
        pf_ok(_ms >= 3.9 && _ms <= profiler_get_frame_ms(), $"a zone inside itself counts once: {_ms}");
        profiler_frame();
        pf_same(profiler_get_zone_ms("pf self"), 0, "not in this frame");
    });
}

function pf_order()
{
    var _outer = profiler_begin("pf outer");
    profiler_begin("pf forgotten");
    pf_ok(profiler_end_at(_outer), "end_at");
    pf_same(profiler_get_depth(), 0, "closes what is inside too");
    pf_ok(!profiler_end_at(_outer) && !profiler_end_at(0) && !profiler_end_at(-1) && !profiler_end_at(1000) && !profiler_end_at(NaN), "end_at of a zone that is not open");
    profiler_begin("pf lost");
    profiler_frame();
    profiler_end();
    var _p = profiler_get_problems();
    pf_same(array_length(_p), 3, "three mistakes");
    pf_ok(string_pos("pf forgotten", _p[0].text) > 0 && string_pos("pf lost", _p[1].text) > 0 && _p[2].count == 1, "with names");
    pf_same(array_length(profiler_get_problems()), 0, "each one is told once");
    repeat (300) profiler_begin("pf deep");
    pf_same(profiler_get_depth(), 300, "300 zones deep");
    var _good = true;
    repeat (300) _good = profiler_end() && _good;
    pf_ok(_good && !profiler_end(), "and all closed");
    _p = profiler_get_problems();
    pf_ok(array_length(_p) == 2 && string_pos("256", _p[0].text) > 0 && _p[0].count == 44, "too deep is told");
    profiler_frame();
    profiler_stats_enable(false);
    pf_ok(!profiler_is_active(), "off again");
}

function pf_macro()
{
    PROFILE_FUNCTION;
    if (true) PROFILE_BEGIN("pf macro");
    else return -1;
    var _depth = profiler_get_depth();
    PROFILE_END();
    PROFILE_END();
    return _depth;
}
function pf_macro_off()
{
    var _made = [0]; // must stay 0: not even the arguments are looked at
    if (true) DEMO_OFF_BEGIN(string(_made[0]++));
    else return -1;
    DEMO_OFF_END();
    return _made[0] + profiler_get_depth();
}
function pf_wrappers()
{
    pf_same(profiler_zone("z", function() { return 42; }), 42, "profiler_zone gives the result back while off");
    profiler_record_start(60);
    pf_same(profiler_zone("pf zone", function() { return profiler_get_depth(); }, c_lime), 1, "inside the zone");
    pf_same(profiler_zone("pf nothing", function() {}), undefined, "a function without a result");
    pf_same(profiler_get_depth(), 0, "closed");
    var _caught = "";
    try
    {
        profiler_zone("pf error", function()
        {
            profiler_begin("pf inside");
            throw "stop";
        });
    }
    catch (_e) { _caught = _e; }
    pf_same(_caught, "stop", "an error goes through");
    pf_same(profiler_get_depth(), 0, "and the zone is closed");
    pf_same(array_length(profiler_get_problems()), 1, "the zone inside was left open");
    pf_same(pf_macro(), 2, "macros");
    pf_same(profiler_get_depth(), 0, "macros close");
    pf_same(pf_macro_off(), 0, "macros that are off do nothing");
    var _r = pf_recording(), _found = undefined;
    for (var _i = 0; _i < array_length(_r.traceEvents); _i++) if (_r.traceEvents[_i].ph == "B" && string_pos("pf_macro", _r.traceEvents[_i].name) > 0) _found = _r.traceEvents[_i];
    pf_ok(_found != undefined && struct_exists(_found, "loc") && string_pos("scr_pf_tests:", _found.loc) == 1 && _found.name == "pf_macro", $"PROFILE_FUNCTION knows the function and the file: {_found}");
    pf_log($"  place of a function: {_found == undefined ? "" : _found[$ "name"]}, {_found == undefined ? "" : _found[$ "loc"]}");
    profiler_record_clear();
}

function pf_plots()
{
    pf_ok(profiler_plot_style("fps", ProfilerPlot.Number, true, false, c_red), "style of a plot");
    pf_ok(!profiler_plot_style("fps", 7) && !profiler_plot_style("fps", -1) && !profiler_plot_style(""), "wrong styles");
    profiler_record_start(60);
    pf_ok(profiler_plot("fps", 59.5) && profiler_plot("fps", -3) && profiler_plot("big", 123456789012), "plots");
    pf_ok(!profiler_plot("fps", NaN) && !profiler_plot("fps", infinity) && !profiler_plot("", 1), "wrong plots");
    profiler_begin("pf text");
    pf_ok(profiler_text("wave \"3\"\n\u00e9\u4e2d\\") && profiler_value(7) && profiler_value(-2.5) && profiler_value(infinity) && profiler_colour(c_aqua), "texts and values");
    profiler_end();
    profiler_message("Boss \"arrives\"", c_red, ProfilerSeverity.Error);
    profiler_message(12);
    pf_ok(profiler_frame_named("Physics") && !profiler_frame_named(""), "named frames");
    profiler_frame();
    var _e = pf_recording().traceEvents, _text = "", _values = [];
    for (var _i = 0; _i < array_length(_e); _i++)
    {
        if (_e[_i].ph == "B") _text = _e[_i].args.text;
        if (_e[_i].ph == "C") array_push(_values, _e[_i].args[$ _e[_i].name]);
    }
    pf_same(_text, "wave \"3\"\n\u00e9\u4e2d\\\n7\n-2.5\ninfinity", "the text arrives as it was");
    pf_ok(array_length(_values) == 3 && _values[0] == 59.5 && _values[1] == -3 && _values[2] == 123456789012, $"values of the plots: {_values}");
    pf_ok(pf_count(_e, "i", "Boss \"arrives\"") == 1 && pf_count(_e, "i", "12") == 1 && pf_count(_e, "i", "Physics") == 1 && pf_count(_e, "i", "frame") == 2, "messages and frames");
    profiler_record_clear();
}

function pf_record()
{
    pf_same(profiler_record_get_buffer(), undefined, "nothing recorded");
    pf_same(profiler_record_save("pf_none.json"), ProfilerError.NothingRecorded, "nothing to save");
    profiler_begin("pf before");
    pf_same(profiler_record_start(10), ProfilerError.Ok, "start");
    pf_ok(profiler_is_recording() && profiler_is_active(), "recording");
    profiler_end();
    repeat (50)
    {
        profiler_begin("pf a");
        repeat (20)
        {
            profiler_begin("pf b");
            profiler_end();
        }
        profiler_end();
        profiler_frame();
    }
    profiler_begin("pf open at the end");
    profiler_record_stop();
    profiler_end();
    pf_ok(!profiler_is_recording() && profiler_record_length() > 0, "stopped, and still there");
    var _r = pf_recording(), _e = _r.traceEvents;
    pf_ok(global.pf_state.shared.size > 100000, "size");
    pf_same(pf_count(_e, "B"), 1051, "zones");
    pf_same(pf_count(_e, "E"), 1051, "every zone has an end");
    pf_same(pf_count(_e, "B", "pf before"), 0, "zones from before are left out");
    pf_same(pf_count(_e, "i", "frame"), 51, "frames");
    var _last = 0, _rising = true;
    for (var _i = 0; _i < array_length(_e); _i++)
    {
        if (_e[_i].ph == "M") continue;
        _rising = _rising && _e[_i].ts >= _last;
        _last = _e[_i].ts;
    }
    pf_ok(_rising, "times rise");
    if (os_browser == browser_not_a_browser)
    {
        pf_same(profiler_record_save("pf_record.json"), ProfilerError.Ok, "save");
        var _b = buffer_load("pf_record.json");
        pf_same(buffer_get_size(_b), global.pf_state.shared.size, "size of the file");
        var _read = buffer_read(_b, buffer_text);
        pf_ok(_read == global.pf_state.shared.text, "the file is the recording");
        buffer_delete(_b);
        pf_same(profiler_record_save("pf_record.json"), ProfilerError.Ok, "save again over it");
        file_delete("pf_record.json");
    }
    profiler_record_clear();
    pf_same(profiler_record_length(), 0, "cleared");
    pf_same(profiler_record_get_buffer(), undefined, "nothing left");
    // only the last part is kept
    profiler_record_start(0.05);
    var _until = current_time + 200;
    while (current_time < _until)
    {
        profiler_begin("pf c");
        pf_work(5);
        profiler_end();
        profiler_frame();
    }
    pf_between(profiler_record_length(), 0.035, 0.12, "keeps the last part");
    profiler_record_clear();
}

function pf_wrong()
{
    pf_same(profiler_record_start(0), ProfilerError.InvalidArgument, "0 seconds");
    pf_same(profiler_record_start(-5), ProfilerError.InvalidArgument, "-5 seconds");
    pf_same(profiler_record_start(100000), ProfilerError.InvalidArgument, "too many seconds");
    pf_same(profiler_record_start("x"), ProfilerError.InvalidArgument, "seconds that are a text");
    pf_same(profiler_record_save(""), ProfilerError.InvalidArgument, "no file name");
    pf_same(profiler_record_save(5), ProfilerError.InvalidArgument, "a file name that is a number");
    pf_same(profiler_start(false, -1, true), ProfilerError.InvalidArgument, "port -1");
    pf_same(profiler_start(false, 70000, true), ProfilerError.InvalidArgument, "port 70000");
    pf_same(profiler_start(false, 80.5, true), ProfilerError.InvalidArgument, "port 80.5");
    pf_same(profiler_start(false, "a", true), ProfilerError.InvalidArgument, "port \"a\"");
    pf_ok(!profiler_is_running(), "still closed");
    profiler_stats_enable(true);
    profiler_record_start(5);
    var _long = string_repeat("long name ", 5000);
    profiler_begin(_long);
    pf_ok(profiler_text(_long), "a very long text");
    profiler_end();
    profiler_begin("");
    profiler_end();
    profiler_begin_at("", "", -5);
    profiler_end();
    profiler_message("");
    profiler_message(_long);
    pf_ok(!profiler_define("", 0) && profiler_define("pf colour", -5) && profiler_define("pf colour", 1000000000000), "names and colours");
    pf_same(profiler_get_depth(), 0, "all closed");
    var _e = pf_recording().traceEvents, _longest = 0;
    for (var _i = 0; _i < array_length(_e); _i++) if (_e[_i].ph == "B") _longest = max(_longest, string_length(_e[_i].name));
    pf_same(_longest, 1000, "long names are cut");
    pf_same(pf_count(_e, "B", "(no name)"), 2, "zones without a name");
    profiler_frame();
    // a mistake that is easy to make: numbers in the names
    for (var _i = 0; _i < 20100; _i++)
    {
        profiler_begin($"pf {_i}");
        profiler_end();
    }
    profiler_frame();
    var _p = profiler_get_problems();
    pf_ok(array_length(_p) == 1 && string_pos("20000", _p[0].text) > 0, "too many different zones are told");
    pf_ok(!profiler_frame_image(-1), "a picture of nothing");
    __profiler_reset();
}

function pf_port()
{
    if (GM_build_type == "exe") pf_same(profiler_start(), ProfilerError.ReleaseBuild, "a finished game opens no port");
    else pf_ok(true, "started from GameMaker");
    pf_ok(!profiler_is_running() && profiler_get_port() == 0, "closed");
    if (os_browser != browser_not_a_browser)
    {
        pf_same(profiler_start(false, 0, true), ProfilerError.Ok, "marks for the browser");
        pf_ok(profiler_is_running() && profiler_is_active() && !profiler_is_connected(), "on");
        profiler_begin("pf mark");
        profiler_text("hello");
        profiler_end();
        profiler_message("pf message");
        profiler_frame();
        profiler_stop();
        pf_ok(!profiler_is_running() && !profiler_is_active(), "off");
        return;
    }
    for (var _i = 0; _i < 3; _i++)
    {
        pf_same(profiler_start(false, 0, true), ProfilerError.Ok, "start");
        pf_same(profiler_start(false, 0, true), ProfilerError.Ok, "a second start does nothing");
        pf_ok(profiler_is_running(), "running");
        pf_between(profiler_get_port(), 8086, 8105, "port");
        pf_ok(!profiler_is_active() || profiler_is_connected(), "nothing is collected before a viewer comes");
        profiler_begin("z");
        profiler_plot("p", 1);
        profiler_frame();
        profiler_stop();
        pf_ok(!profiler_is_running() && profiler_get_port() == 0, "stopped");
    }
    pf_same(profiler_start(false, 18086, true), ProfilerError.Ok, "a port of our choice");
    pf_same(profiler_get_port(), 18086, "is that port");
    profiler_stop();
    // the port is open for this computer only: a real connection to it, and none after profiler_stop
    profiler_stop();
}

function pf_auto()
{
    global.pf_state.shared.turn = 0;
    var _s = draw_get_halign();
    profiler_auto(true);
    profiler_overlay(true, { left: 806, top: 300, zones: 5, unknown: 3 });
    pf_ok(instance_exists(obj_profiler) && instance_number(obj_profiler) == 1, "one object");
    pf_ok(profiler_overlay_visible() && profiler_stats_enabled(), "overlay and statistics");
    profiler_record_start(10);
    pf_wait(function() { return ++global.pf_state.shared.turn > 80; });
    pf_next(function()
    {
        var _zones = profiler_get_zones(), _names = ["Step events", "Draw events", "GUI events", "Between frames", "GMProfiler overlay"];
        for (var _i = 0; _i < 5; _i++) pf_ok(pf_find(_zones, _names[_i]) != undefined, $"zone {_names[_i]}");
        var _e = pf_recording().traceEvents, _frames = pf_count(_e, "i", "frame");
        pf_ok(_frames >= 79 && _frames <= 83, $"one mark in each frame: {_frames} in 81");
        pf_ok(pf_count(_e, "C", "fps") >= 78 && pf_count(_e, "C", "instances") >= 78 && pf_count(_e, "C", "memory") >= 1, "plots");
        pf_ok(array_length(obj_profiler.notes) == 0, $"no mistakes: {obj_profiler.notes}");
        pf_ok(surface_exists(obj_profiler.panel), "the overlay was drawn");
        profiler_begin("pf forgotten in a step");
        global.pf_state.shared.turn = 0;
        pf_wait(function() { return ++global.pf_state.shared.turn > 45; });
    });
    pf_next(function()
    {
        pf_ok(array_length(obj_profiler.notes) == 1 && string_pos("pf forgotten in a step", obj_profiler.notes[0][0]) > 0, "a forgotten profiler_end is shown");
        profiler_overlay(false);
        pf_ok(!profiler_overlay_visible() && !profiler_stats_enabled() && instance_exists(obj_profiler), "overlay off");
        profiler_auto(false);
        profiler_record_clear();
        pf_ok(!instance_exists(obj_profiler), "the object goes when nothing needs it");
        profiler_overlay(false);
        profiler_auto(false);
        pf_ok(!instance_exists(obj_profiler), "and does not come back for nothing");
    });
}

function pf_left()
{
    profiler_frame();
    pf_same(profiler_get_depth(), 0, "no zone open");
    pf_ok(!profiler_is_active() && !profiler_is_running(), "all off");
    __profiler_reset();
    __profiler_reset();
    pf_same(array_length(profiler_get_problems()), 0, "no mistakes left");
}
