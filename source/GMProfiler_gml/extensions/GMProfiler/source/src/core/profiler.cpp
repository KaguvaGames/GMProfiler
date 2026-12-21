#include "profiler.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>

namespace gmprofiler
{

std::int64_t now_ns()
{
    return std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// Only plain ASCII comes out: Java's strings can't take every UTF-8 text. Bytes that are no UTF-8 become "?"
void json_text(std::string& out, std::string_view s)
{
    char hex[16];
    out += '"';
    for (std::size_t i = 0; i < s.size();)
    {
        const unsigned char c = static_cast<unsigned char>(s[i]);
        if (c < 0x80)
        {
            if (c == '"' || c == '\\')
            {
                out += '\\';
                out += char(c);
            }
            else if (c < 0x20 || c == 0x7f)
            {
                std::snprintf(hex, sizeof(hex), "\\u%04x", unsigned(c));
                out += hex;
            }
            else out += char(c);
            ++i;
            continue;
        }
        const std::size_t more = c >= 0xf0 && c < 0xf5 ? 3 : c >= 0xe0 && c < 0xf0 ? 2 : c >= 0xc2 && c < 0xe0 ? 1 : 0;
        std::uint32_t code = more == 3 ? c & 7u : more == 2 ? c & 15u : c & 31u;
        bool good = more > 0 && i + more < s.size();
        for (std::size_t k = 1; good && k <= more; ++k)
        {
            const unsigned char d = static_cast<unsigned char>(s[i + k]);
            if ((d & 0xc0) != 0x80) good = false;
            code = (code << 6) | (d & 63u);
        }
        const std::uint32_t least = more == 3 ? 0x10000u : more == 2 ? 0x800u : 0x80u;
        if (!good || code < least || (code >= 0xd800 && code < 0xe000) || code > 0x10ffff)
        {
            out += '?';
            ++i;
            continue;
        }
        if (code >= 0x10000)
        {
            code -= 0x10000;
            std::snprintf(hex, sizeof(hex), "\\u%04x\\u%04x", unsigned(0xd800 + (code >> 10)), unsigned(0xdc00 + (code & 0x3ff)));
        }
        else std::snprintf(hex, sizeof(hex), "\\u%04x", unsigned(code));
        out += hex;
        i += more + 1;
    }
    out += '"';
}

static std::string number_text(double v, int digits)
{
    char text[400];
    std::snprintf(text, sizeof(text), "%.*f", digits, v);
    for (char* c = text; *c; ++c)
        if (*c == ',') *c = '.'; // a program may have set another language's numbers
    return text;
}
static std::string short_number(double v)
{
    char text[64];
    std::snprintf(text, sizeof(text), "%.15g", v);
    for (char* c = text; *c; ++c)
        if (*c == ',') *c = '.';
    return text;
}

// Cuts a text that is too long, never through the middle of a letter
static std::string_view cut(std::string_view s, std::size_t most)
{
    if (s.size() <= most) return s;
    while (most > 0 && (static_cast<unsigned char>(s[most]) & 0xc0) == 0x80) --most;
    return s.substr(0, most);
}

// "gml_Script_find@anon@1018@Swarm@scr_swarm", as _GMFUNCTION_ gives it, becomes "find (Swarm)"
std::string short_function(std::string_view name)
{
    for (std::string_view head : {"gml_Script_", "gml_GlobalScript_", "gml_Object_", "gml_Room_"})
        if (name.size() > head.size() && name.substr(0, head.size()) == head)
        {
            name.remove_prefix(head.size());
            break;
        }
    std::string out;
    int parts = 0;
    while (parts < 2)
    {
        const std::size_t at = name.find('@');
        const std::string_view part = name.substr(0, at);
        const bool counts = !part.empty() && part.find_first_not_of("0123456789") != std::string_view::npos && (parts == 0 || part != "anon");
        if (counts)
        {
            if (parts == 1) out += " (";
            out += part;
            if (parts == 1) out += ')';
            ++parts;
        }
        if (at == std::string_view::npos) break;
        name.remove_prefix(at + 1);
    }
    return out;
}

Profiler::Profiler() { first_names(); }

void Profiler::first_names()
{
    // [0] takes the place of all names that are one too many
    int index = 0;
    find("(too many different zones)", index);
    keep("(too many different names)");
}

// ------------------------------------------------------------------------------------------------------------------- zones

Zone* Profiler::find(std::string_view name, int& index)
{
    name = cut(name, 1000);
    const auto it = zone_names_.find(name);
    if (it != zone_names_.end())
    {
        index = it->second;
        return zones_[std::size_t(index)].get();
    }
    if (zones_.size() >= std::size_t(kMaxNames))
    {
        problem("More than 20000 different zones. Give a zone one name, and put what changes into profiler_text or profiler_value");
        index = 0;
        return zones_[0].get();
    }
    auto zone = std::make_unique<Zone>();
    zone->name = name;
    zone->place = {zone->name.c_str(), "", "GML", 0, 0};
    index = int(zones_.size());
    zone_names_.emplace(zone->name, index);
    zones_.push_back(std::move(zone));
    return zones_.back().get();
}

const char* Profiler::keep(std::string_view name, int* index)
{
    name = cut(name, 1000);
    const auto it = name_index_.find(name);
    int i = 0;
    if (it != name_index_.end()) i = it->second;
    else if (names_.size() < std::size_t(kMaxNames))
    {
        i = int(names_.size());
        names_.push_back(std::make_unique<std::string>(name));
        name_index_.emplace(*names_.back(), i);
    }
    else problem("More than 20000 different names of plots and frames");
    if (index) *index = i;
    return names_[std::size_t(i)]->c_str();
}

bool Profiler::define(std::string_view name, std::uint32_t rgb, std::string_view group, bool idle)
{
    if (name.empty()) return false;
    int index = 0;
    Zone* z = find(name, index);
    if (index == 0) return false;
    group = cut(group, 1000);
    if (z->shown)
    {
        if (z->place.colour != rgb) z->late_colour = rgb;
    }
    else
    {
        z->place.colour = rgb;
        z->function = group;
        z->place.function = z->function.c_str();
    }
    z->group = group;
    z->idle = idle;
    return true;
}

int Profiler::skip()
{
    if (depth_ < kMaxDepth) stack_[depth_].zone = nullptr;
    return ++depth_;
}

int Profiler::begin(std::string_view name)
{
    if (!active()) return skip();
    int index = 0;
    Zone* z = find(name.empty() ? std::string_view("(no name)") : name, index);
    return open(z, index);
}

int Profiler::begin_at(std::string_view function, std::string_view file, int line)
{
    if (!active()) return skip();
    place_key_.assign(function);
    place_key_ += '\n';
    place_key_ += file;
    char number[16];
    std::snprintf(number, sizeof(number), ":%d", line);
    place_key_ += number;
    const auto it = places_.find(place_key_);
    int index = 0;
    Zone* z = nullptr;
    if (it != places_.end())
    {
        index = it->second;
        z = zones_[std::size_t(index)].get();
    }
    else
    {
        const std::string name = short_function(function);
        z = find(name.empty() ? std::string_view("(no name)") : name, index);
        if (index != 0 && !z->shown)
        {
            z->file = short_function(cut(file, 1000));
            z->function = cut(function, 1000);
            z->place.function = z->function.c_str();
            z->place.file = z->file.c_str();
            z->place.line = std::uint32_t(std::max(line, 0));
        }
        if (places_.size() < std::size_t(kMaxNames)) places_.emplace(place_key_, index);
    }
    return open(z, index);
}

int Profiler::open(Zone* z, int index)
{
    if (depth_ >= kMaxDepth)
    {
        problem("Zones are more than 256 deep. Is one opened in a loop and never closed?");
        return ++depth_;
    }
    Open& o = stack_[depth_++];
    o.zone = z;
    o.index = index;
    o.inside = 0;
    o.stats = stats_;
    o.record_run = 0;
    o.link = LinkZone{};
    if (link_connected())
    {
        z->shown = true;
        o.link = link_begin(&z->place);
        if (z->late_colour && o.link.active) link_colour(o.link, z->late_colour);
    }
    if (recording_)
    {
        record(What::Begin, std::uint32_t(index), 0);
        if (recording_)
        {
            o.record_run = record_run_;
            o.record_at = std::uint32_t(chunks_.back().events.size() - 1);
        }
    }
    if (o.stats) ++z->open;
    o.begin = now_ns(); // last, so that our own work stays outside
    return depth_;
}

// Ends the innermost zone. left_open: the game forgot to
void Profiler::close(bool left_open)
{
    --depth_;
    if (depth_ >= kMaxDepth) return;
    Open& o = stack_[depth_];
    Zone* z = o.zone;
    if (!z) return;
    const std::int64_t now = now_ns();
    o.zone = nullptr;
    if (left_open) problem("The zone \"" + z->name + "\" was not closed: profiler_end is missing");
    if (o.link.active && link_started()) link_end(o.link);
    if (recording_ && o.record_run == record_run_) record(What::End, std::uint32_t(o.index), 0);
    if (!o.stats || !stats_) return;
    if (z->open > 0) --z->open;
    const std::int64_t length = now - o.begin;
    if (!z->touched)
    {
        z->touched = true;
        touched_.push_back(o.index);
    }
    if (z->open == 0) z->total += length; // a zone inside itself counts once
    z->self += std::max<std::int64_t>(length - o.inside, 0);
    ++z->calls;
    if (depth_ > 0) stack_[depth_ - 1].inside += length;
    if (z->idle) now_.idle += length;
    if (now_.spans.size() < kMaxFrameSpans) now_.spans.push_back({o.index, depth_, o.begin, now});
}

bool Profiler::end()
{
    if (depth_ == 0)
    {
        if (active() && !changed_) problem("profiler_end without a profiler_begin");
        return false;
    }
    close(false);
    return true;
}

bool Profiler::end_at(int handle)
{
    if (handle < 1 || handle > depth_) return false; // closed already, for example by the end of the frame
    while (depth_ > handle) close(true);
    close(false);
    return true;
}

bool Profiler::text(std::string_view text)
{
    if (depth_ == 0 || depth_ > kMaxDepth || !stack_[depth_ - 1].zone) return false;
    Open& o = stack_[depth_ - 1];
    text = cut(text, kMaxText);
    if (o.link.active && link_started()) link_text(o.link, text.data(), text.size());
    if (recording_ && o.record_run == record_run_) chunks_.back().texts.emplace_back(o.record_at, std::string(text));
    return true;
}

bool Profiler::value(double value)
{
    // Tracy's values are whole numbers from 0 up; the others go as a text
    if (!std::isfinite(value)) return text(std::isnan(value) ? "NaN" : "infinity");
    if (value < 0 || value > 9007199254740992.0 || value > std::floor(value)) return text(short_number(value));
    if (depth_ == 0 || depth_ > kMaxDepth || !stack_[depth_ - 1].zone) return false;
    Open& o = stack_[depth_ - 1];
    if (o.link.active && link_started()) link_value(o.link, std::uint64_t(value));
    if (recording_ && o.record_run == record_run_) chunks_.back().texts.emplace_back(o.record_at, number_text(value, 0));
    return true;
}

bool Profiler::colour(std::uint32_t rgb)
{
    if (depth_ == 0 || depth_ > kMaxDepth || !stack_[depth_ - 1].zone) return false;
    Open& o = stack_[depth_ - 1];
    if (o.link.active && link_started()) link_colour(o.link, rgb);
    return true;
}

// ------------------------------------------------------------------------------------------------------------------ frames

void Profiler::frame()
{
    while (depth_ > 0) close(true);
    const std::int64_t now = now_ns();
    if (link_connected()) link_frame(nullptr);
    if (stats_)
    {
        now_.end = now;
        for (int i : touched_before_) zones_[std::size_t(i)]->last = 0;
        for (int i : touched_)
        {
            Zone& z = *zones_[std::size_t(i)];
            z.last = z.total;
            z.sum += z.total;
            z.sum_self += z.self;
            z.sum_calls += z.calls;
            z.worst = std::max(z.worst, z.total);
            z.total = z.self = 0;
            z.calls = 0;
            z.touched = false;
        }
        touched_before_.swap(touched_);
        touched_.clear();
        std::swap(last_, now_);
        ++window_frames_;
        // the first frame after switching on is not whole
        if (!changed_ && last_.busy() > slowest_.busy()) slowest_ = last_;
        now_.begin = now;
        now_.idle = 0;
        now_.spans.clear();
        publish(now);
    }
    if (recording_)
    {
        chunks_.emplace_back();
        chunks_.back().begin = now;
        trim();
    }
    changed_ = false;
}

void Profiler::publish(std::int64_t now)
{
    if (now - window_ >= 500000000 && window_frames_ > 0)
    {
        const double frames = window_frames_;
        for (const auto& p : zones_)
        {
            Zone& z = *p;
            z.ms = double(z.sum) / frames / 1e6;
            z.self_ms = double(z.sum_self) / frames / 1e6;
            z.per_frame = double(z.sum_calls) / frames;
            z.max_ms = double(z.worst) / 1e6;
            z.sum = z.sum_self = z.sum_calls = z.worst = 0;
        }
        window_ = now;
        window_frames_ = 0;
    }
    // the slowest frame of the last 3 to 6 seconds
    if (now - slow_window_ >= 3000000000)
    {
        std::swap(slowest_before_, slowest_);
        slowest_ = Frame{};
        slow_window_ = now;
    }
}

void Profiler::stats(bool on)
{
    if (on == stats_) return;
    stats_ = on;
    changed_ = true;
    const std::int64_t now = now_ns();
    for (const auto& p : zones_)
    {
        Zone& z = *p;
        z.open = 0;
        z.touched = false;
        z.total = z.self = z.last = z.sum = z.sum_self = z.sum_calls = z.worst = 0;
        z.calls = 0;
        z.ms = z.self_ms = z.max_ms = z.per_frame = 0;
    }
    for (int i = 0; i < std::min(depth_, kMaxDepth); ++i) stack_[i].stats = false;
    touched_.clear();
    touched_before_.clear();
    now_ = last_ = slowest_ = slowest_before_ = Frame{};
    now_.begin = last_.begin = last_.end = window_ = slow_window_ = now;
    window_frames_ = 0;
}

double Profiler::zone_ms(std::string_view name) const
{
    const auto it = zone_names_.find(name);
    return it == zone_names_.end() ? 0.0 : double(zones_[std::size_t(it->second)]->last) / 1e6;
}

static void zone_head(std::string& out, const Zone& z)
{
    out += "{\"name\":";
    json_text(out, z.name);
    out += ",\"colour\":" + std::to_string(z.late_colour ? z.late_colour : z.place.colour);
    out += z.idle ? ",\"idle\":true" : ",\"idle\":false";
}

// The ones with the most work of their own first
std::string Profiler::zones_json(int most) const
{
    std::vector<const Zone*> list;
    for (const auto& z : zones_)
        if (z->per_frame > 0) list.push_back(z.get());
    std::stable_sort(list.begin(), list.end(), [](const Zone* a, const Zone* b) { return a->self_ms > b->self_ms; });
    if (most >= 0 && list.size() > std::size_t(most)) list.resize(std::size_t(most));
    std::string out = "[";
    for (const Zone* z : list)
    {
        if (out.size() > 1) out += ',';
        zone_head(out, *z);
        out += ",\"group\":";
        json_text(out, z->group);
        out += ",\"ms\":" + number_text(z->ms, 6) + ",\"self_ms\":" + number_text(z->self_ms, 6);
        out += ",\"max_ms\":" + number_text(z->max_ms, 6) + ",\"calls\":" + number_text(z->per_frame, 3) + "}";
    }
    return out + "]";
}

std::string Profiler::frame_json(int which) const
{
    const Frame& f = which == 0 ? last_ : (slowest_.busy() >= slowest_before_.busy() ? slowest_ : slowest_before_);
    std::vector<Span> spans = f.spans;
    std::stable_sort(spans.begin(), spans.end(), [](const Span& a, const Span& b) { return a.begin != b.begin ? a.begin < b.begin : a.depth < b.depth; });
    std::string out = "{\"ms\":" + number_text(double(f.end - f.begin) / 1e6, 6) + ",\"busy_ms\":" + number_text(double(f.busy()) / 1e6, 6) + ",\"spans\":[";
    bool first = true;
    for (const Span& s : spans)
    {
        const std::int64_t begin = std::max(s.begin, f.begin);
        if (!first) out += ',';
        first = false;
        zone_head(out, *zones_[std::size_t(s.zone)]);
        out += ",\"level\":" + std::to_string(s.depth) + ",\"at\":" + number_text(double(begin - f.begin) / 1e6, 6);
        out += ",\"ms\":" + number_text(double(s.end - begin) / 1e6, 6) + "}";
    }
    return out + "]}";
}

// ------------------------------------------------------------------------------------------- plots, messages, named frames

bool Profiler::frame_named(std::string_view name)
{
    if (name.empty()) return false;
    if (!active()) return true;
    int index = 0;
    const char* kept = keep(name, &index);
    if (index == 0) return false;
    if (link_connected()) link_frame(kept);
    if (recording_) record(What::NamedFrame, std::uint32_t(index), 0);
    return true;
}

bool Profiler::plot(std::string_view name, double value)
{
    if (name.empty() || !std::isfinite(value)) return false;
    if (!link_connected() && !recording_) return true;
    int index = 0;
    const char* kept = keep(name, &index);
    if (index == 0) return false;
    if (link_connected()) link_plot(kept, value);
    if (recording_) record(What::Plot, std::uint32_t(index), value);
    return true;
}

bool Profiler::plot_config(std::string_view name, int type, bool step, bool fill, std::uint32_t rgb)
{
    if (name.empty() || type < 0 || type > 3) return false;
    int index = 0;
    const char* kept = keep(name, &index);
    if (index == 0) return false;
    const PlotStyle style{kept, type, step, fill, rgb};
    const auto same = std::find_if(plot_styles_.begin(), plot_styles_.end(), [kept](const PlotStyle& p) { return p.name == kept; });
    if (same == plot_styles_.end()) plot_styles_.push_back(style);
    else *same = style;
    if (link_started()) link_plot_config(kept, type, step, fill, rgb);
    return true;
}

void Profiler::message(std::string_view text, std::uint32_t rgb, int severity)
{
    text = cut(text, kMaxText);
    if (link_connected()) link_message(text.data(), text.size(), rgb, std::clamp(severity, 0, 5));
    if (recording_) record(What::Message, 0, 0, text);
}

// Facts about the game, shown in the viewer's "Trace information"
void Profiler::info(std::string_view text)
{
    if (infos_.size() >= 100) return;
    infos_.emplace_back(cut(text, kMaxText));
    if (link_started()) link_info(infos_.back().data(), infos_.back().size());
}

// ------------------------------------------------------------------------------------------------------------------- Tracy

void Profiler::start(bool network, int port)
{
    if (link_started()) return;
    changed_ = true;
    link_start(network, port);
    for (const PlotStyle& p : plot_styles_) link_plot_config(p.name, p.type, p.step, p.fill, p.rgb);
    for (const std::string& i : infos_) link_info(i.data(), i.size());
}

void Profiler::stop()
{
    if (!link_started()) return;
    for (int i = 0; i < std::min(depth_, kMaxDepth); ++i) stack_[i].link = LinkZone{};
    changed_ = true;
    link_stop();
}

// -------------------------------------------------------------------------------------------------------------- recordings

bool Profiler::record_start(double seconds)
{
    if (!(seconds > 0) || seconds > 3600) return false;
    record_clear();
    if (++record_run_ == 0) record_run_ = 1;
    record_limit_ = seconds;
    recording_ = true;
    changed_ = true;
    chunks_.emplace_back();
    chunks_.back().begin = now_ns();
    return true;
}

void Profiler::record_clear()
{
    recording_ = false;
    chunks_.clear();
    recorded_ = 0;
    parts_.clear();
    parts_.shrink_to_fit();
}

void Profiler::record(What what, std::uint32_t index, double value, std::string_view text)
{
    Chunk& c = chunks_.back();
    if (c.events.size() >= kMaxRecorded)
    {
        problem("The recording is full: profiler_frame was not called, so no old frame could be dropped");
        recording_ = false;
        return;
    }
    if (what == What::Message) c.texts.emplace_back(std::uint32_t(c.events.size()), std::string(text));
    c.events.push_back({what, index, now_ns(), value});
    ++recorded_;
}

// Drops the oldest frames
void Profiler::trim()
{
    const std::int64_t oldest = chunks_.back().begin - std::int64_t(record_limit_ * 1e9);
    while (chunks_.size() > 1 && (chunks_[1].begin < oldest || recorded_ > kMaxRecorded))
    {
        recorded_ -= chunks_.front().events.size();
        chunks_.pop_front();
    }
}

double Profiler::record_seconds() const
{
    if (chunks_.empty()) return 0;
    const Chunk& last = chunks_.back();
    const std::int64_t end = last.events.empty() ? last.begin : last.events.back().time;
    return double(end - chunks_.front().begin) / 1e9;
}

// Chrome's trace format: Tracy's tracy-import-chrome, Perfetto and chrome://tracing read it
int Profiler::record_build(std::string_view title)
{
    parts_.clear();
    if (chunks_.empty()) return 0;
    const std::int64_t zero = chunks_.front().begin;
    std::string out = "{\"displayTimeUnit\":\"ms\",\"otherData\":{\"made_by\":\"GMProfiler\",\"title\":";
    json_text(out, title);
    out += "},\"traceEvents\":[\n{\"ph\":\"M\",\"pid\":1,\"tid\":1,\"name\":\"thread_name\",\"args\":{\"name\":\"GameMaker\"}}";
    auto head = [&out, zero](const char* kind, std::int64_t time, std::string_view name) {
        out += ",\n{\"ph\":\"";
        out += kind;
        out += "\",\"pid\":1,\"tid\":1,\"ts\":" + number_text(double(time - zero) / 1000.0, 3) + ",\"name\":";
        json_text(out, name);
    };
    for (const Chunk& c : chunks_)
    {
        head("i", c.begin, "frame");
        out += ",\"s\":\"t\"}";
        // several texts of one zone, in the order they came
        std::vector<std::pair<std::uint32_t, const std::string*>> sorted;
        for (const auto& t : c.texts) sorted.emplace_back(t.first, &t.second);
        std::stable_sort(sorted.begin(), sorted.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
        std::size_t at = 0;
        std::vector<std::uint32_t> open;
        for (std::uint32_t i = 0; i < c.events.size(); ++i)
        {
            const Event& e = c.events[i];
            std::string text;
            for (bool first = true; at < sorted.size() && sorted[at].first == i; ++at, first = false)
            {
                if (!first) text += '\n';
                text += *sorted[at].second;
            }
            if (e.what == What::Begin)
            {
                const Zone& z = *zones_[e.index];
                head("B", e.time, z.name);
                if (!z.group.empty())
                {
                    out += ",\"cat\":";
                    json_text(out, z.group);
                }
                if (z.place.line > 0)
                {
                    out += ",\"loc\":";
                    json_text(out, z.file + ":" + std::to_string(z.place.line));
                }
                if (!text.empty())
                {
                    out += ",\"args\":{\"text\":";
                    json_text(out, text);
                    out += '}';
                }
                out += '}';
                open.push_back(e.index);
            }
            else if (e.what == What::End)
            {
                if (open.empty()) continue;
                head("E", e.time, zones_[e.index]->name);
                out += '}';
                open.pop_back();
            }
            else if (e.what == What::Plot)
            {
                const std::string& name = *names_[e.index];
                head("C", e.time, name);
                out += ",\"args\":{";
                json_text(out, name);
                out += ":" + short_number(e.value) + "}}";
            }
            else
            {
                head("i", e.time, e.what == What::Message ? text : *names_[e.index]);
                out += ",\"s\":\"t\"}";
            }
            if (out.size() > 200000)
            {
                parts_.push_back(std::move(out));
                out = std::string();
            }
        }
        // zones that were open when the recording stopped
        const std::int64_t last = c.events.empty() ? c.begin : c.events.back().time;
        for (; !open.empty(); open.pop_back())
        {
            head("E", last, zones_[open.back()]->name);
            out += '}';
        }
    }
    out += "\n]}\n";
    parts_.push_back(std::move(out));
    return int(parts_.size());
}

std::string Profiler::record_part(int index) const
{
    return index >= 0 && std::size_t(index) < parts_.size() ? parts_[std::size_t(index)] : std::string();
}

// ---------------------------------------------------------------------------------------------------------------- problems

void Profiler::problem(const std::string& text)
{
    const auto it = problems_.find(text);
    if (it != problems_.end())
    {
        ++it->second;
        return;
    }
    if (problem_order_.size() >= 50) return;
    problems_.emplace(text, 1);
    problem_order_.push_back(text);
}

std::string Profiler::problems()
{
    std::string out = "[";
    for (const std::string& p : problem_order_)
    {
        if (out.size() > 1) out += ',';
        out += "{\"text\":";
        json_text(out, p);
        out += ",\"count\":" + std::to_string(problems_[p]) + "}";
    }
    problems_.clear();
    problem_order_.clear();
    return out + "]";
}

void Profiler::reset()
{
    stop();
    stats(false);
    record_clear();
    depth_ = 0;
    problems_.clear();
    problem_order_.clear();
    infos_.clear();
    changed_ = true;
    // Tracy is closed, so nobody has the addresses of the names any more
    plot_styles_.clear();
    places_.clear();
    zone_names_.clear();
    zones_.clear();
    name_index_.clear();
    names_.clear();
    first_names();
}

} // namespace gmprofiler
