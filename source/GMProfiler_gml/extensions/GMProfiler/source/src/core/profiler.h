// Zones, frames, plots, messages, statistics and recordings. No GameMaker in it: the functions of the extension are in
// native/GMProfiler_native.cpp. One thread only, the game's. The same thing for browsers is tools/web/profiler.js.
#pragma once
#include "tracy_link.h"

#include <cstdint>
#include <deque>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <utility>
#include <vector>

namespace gmprofiler
{

constexpr int kMaxDepth = 256;                // zones inside zones; deeper ones are counted but not measured
constexpr int kMaxNames = 20000;              // different zones, plots and frame names; only reset() frees them
constexpr std::size_t kMaxText = 16000;
constexpr std::size_t kMaxFrameSpans = 4000;  // of one frame, for the overlay's timeline
constexpr std::size_t kMaxRecorded = 2000000; // events of a recording

struct Zone
{
    std::string name, function, file, group;
    Place place{};
    bool idle = false;  // waiting, not work
    bool shown = false; // the viewer may have seen it: a new colour must be sent with every zone
    std::uint32_t late_colour = 0;
    int open = 0; // for zones inside themselves
    // of this frame
    bool touched = false;
    std::int64_t total = 0, self = 0;
    int calls = 0;
    // of the last frame that has ended
    std::int64_t last = 0;
    // of the half second that runs, and of the last full one
    std::int64_t sum = 0, sum_self = 0, worst = 0;
    std::int64_t sum_calls = 0;
    double ms = 0, self_ms = 0, max_ms = 0, per_frame = 0;
};

struct Span
{
    std::int32_t zone, depth;
    std::int64_t begin, end;
};
struct Frame
{
    std::int64_t begin = 0, end = 0, idle = 0;
    std::vector<Span> spans;
    std::int64_t busy() const { return end - begin - idle; }
};

class Profiler
{
public:
    Profiler();

    int begin(std::string_view name);
    int begin_at(std::string_view function, std::string_view file, int line);
    bool end();              // the innermost zone
    bool end_at(int handle); // this one, and all that are still open inside it
    bool text(std::string_view text);
    bool value(double value);
    bool colour(std::uint32_t rgb);
    bool define(std::string_view name, std::uint32_t rgb, std::string_view group, bool idle);

    void frame();
    bool frame_named(std::string_view name);
    bool plot(std::string_view name, double value);
    bool plot_config(std::string_view name, int type, bool step, bool fill, std::uint32_t rgb);
    void message(std::string_view text, std::uint32_t rgb, int severity);
    void info(std::string_view text);

    void start(bool network, int port);
    void stop();

    void stats(bool on);
    bool stats_on() const { return stats_; }
    double zone_ms(std::string_view name) const; // in the last frame
    double frame_ms() const { return double(last_.end - last_.begin) / 1e6; }
    double busy_ms() const { return double(last_.busy()) / 1e6; }
    std::string zones_json(int most) const;
    std::string frame_json(int which) const; // 0 the last frame, 1 the slowest of the last seconds
    std::string problems();                  // and forgets them

    bool record_start(double seconds);
    void record_stop() { recording_ = false; }
    void record_clear();
    bool recording() const { return recording_; }
    double record_seconds() const;
    int record_build(std::string_view title); // number of parts
    std::string record_part(int index) const;

    int depth() const { return depth_; }
    bool active() const { return stats_ || recording_ || link_connected(); }
    void reset();

private:
    struct Open
    {
        Zone* zone = nullptr;
        int index = 0;
        std::int64_t begin = 0, inside = 0; // inside: time of the zones in it
        std::uint32_t record_run = 0;       // the recording it is in, 0 = none
        std::uint32_t record_at = 0;
        bool stats = false;
        LinkZone link;
    };
    enum class What : std::uint8_t
    {
        Begin,
        End,
        Plot,
        Message,
        NamedFrame
    };
    struct Event
    {
        What what;
        std::uint32_t index; // zone or name
        std::int64_t time;
        double value;
    };
    struct Chunk // one frame of a recording
    {
        std::int64_t begin = 0;
        std::vector<Event> events;
        std::vector<std::pair<std::uint32_t, std::string>> texts; // for the event with that index
    };
    struct PlotStyle
    {
        const char* name;
        int type;
        bool step, fill;
        std::uint32_t rgb;
    };

    void first_names();
    Zone* find(std::string_view name, int& index);
    int skip(); // a zone that nobody wants to see
    int open(Zone* zone, int index);
    void close(bool left_open);
    const char* keep(std::string_view name, int* index = nullptr); // a name that stays at one address
    void record(What what, std::uint32_t index, double value, std::string_view text = {});
    void trim();
    void problem(const std::string& text);
    void publish(std::int64_t now);

    std::vector<std::unique_ptr<Zone>> zones_;
    std::unordered_map<std::string_view, int> zone_names_;
    std::unordered_map<std::string, int> places_;
    std::string place_key_;
    std::vector<std::unique_ptr<std::string>> names_;
    std::unordered_map<std::string_view, int> name_index_;
    std::vector<PlotStyle> plot_styles_;
    std::vector<std::string> infos_;

    Open stack_[kMaxDepth];
    int depth_ = 0;
    bool stats_ = false;
    bool changed_ = true; // something was switched on in this frame: zones that ended before that are no mistake

    std::vector<int> touched_, touched_before_;
    Frame now_, last_, slowest_, slowest_before_;
    std::int64_t window_ = 0, slow_window_ = 0;
    int window_frames_ = 0;

    bool recording_ = false;
    std::uint32_t record_run_ = 0;
    double record_limit_ = 0;
    std::deque<Chunk> chunks_;
    std::size_t recorded_ = 0;
    std::vector<std::string> parts_;

    std::unordered_map<std::string, int> problems_;
    std::vector<std::string> problem_order_;
};

std::int64_t now_ns();
double process_memory(); // bytes of this program in memory, 0 when the system does not tell
std::string short_function(std::string_view name);
void json_text(std::string& out, std::string_view text);

} // namespace gmprofiler
