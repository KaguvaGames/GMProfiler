// GMProfiler extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMProfiler_native.h"

#include "profiler.h"

#include <chrono>
#include <cmath>
#include <cstring>
#include <thread>

using gm::wire::GMBuffer;
using gmprofiler::Profiler;

#define GMPROFILER_VERSION "1.0.0"
#define TRACY_LIBRARY_VERSION "0.15.1"

namespace
{

// Made at the first call and never freed: Tracy keeps addresses of its names until it is closed. Only the game's thread touches it
Profiler& profiler()
{
    static Profiler* p = new Profiler();
    return *p;
}

// GameMaker's colours are 0xBBGGRR, Tracy's 0xRRGGBB
std::uint32_t rgb(double colour)
{
    if (!(colour >= 0) || colour > 0xffffff) return 0;
    const auto c = static_cast<std::uint32_t>(colour);
    return ((c & 0xff) << 16) | (c & 0xff00) | (c >> 16);
}
int whole(double v, int low, int high)
{
    if (!(v >= low)) return low;
    return v > high ? high : static_cast<int>(v);
}

} // namespace

// ------------------------------------------------------------------------------------------------------------------- zones

double profiler_begin(std::string_view name) { return profiler().begin(name); }
double profiler_begin_at(std::string_view function_name, std::string_view file, double line)
{
    return profiler().begin_at(function_name, file, whole(line, 0, 100000000));
}
bool profiler_end() { return profiler().end(); }
bool profiler_end_at(double zone) { return profiler().end_at(whole(zone, 0, 2000000000)); }
bool profiler_text(std::string_view text) { return profiler().text(text); }
bool profiler_value(double value) { return profiler().value(value); }
bool profiler_colour(double colour) { return profiler().colour(rgb(colour)); }

// -------------------------------------------------------------------------------------------------- frames, plots, messages

void profiler_frame() { profiler().frame(); }
bool profiler_frame_named(std::string_view name) { return profiler().frame_named(name); }
bool profiler_plot(std::string_view name, double value) { return profiler().plot(name, value); }
void profiler_info(std::string_view text) { profiler().info(text); }

// ------------------------------------------------------------------------------------------------------------------- state

void profiler_stop() { profiler().stop(); }
bool profiler_is_running() { return gmprofiler::link_listening() == 1; }
bool profiler_is_connected() { return gmprofiler::link_connected(); }
bool profiler_is_active() { return profiler().active(); }
double profiler_get_port() { return gmprofiler::link_port(); }
double profiler_get_depth() { return profiler().depth(); }
double profiler_get_memory() { return gmprofiler::process_memory(); }
std::string profiler_get_version() { return "GMProfiler " GMPROFILER_VERSION; }
std::string profiler_get_tracy_version() { return TRACY_LIBRARY_VERSION; }

// -------------------------------------------------------------------------------------------------------------- statistics

void profiler_stats_enable(bool enable) { profiler().stats(enable); }
bool profiler_stats_enabled() { return profiler().stats_on(); }
double profiler_get_zone_ms(std::string_view name) { return profiler().zone_ms(name); }
double profiler_get_frame_ms() { return profiler().frame_ms(); }
double profiler_get_busy_ms() { return profiler().busy_ms(); }

// -------------------------------------------------------------------------------------------------------------- recordings

void profiler_record_stop() { profiler().record_stop(); }
void profiler_record_clear() { profiler().record_clear(); }
bool profiler_is_recording() { return profiler().recording(); }
double profiler_record_length() { return profiler().record_seconds(); }

// --------------------------------------------------------------------------------------------------- for GMProfiler_Tools

std::int32_t __profiler_start(bool network, double port)
{
    if (!(port >= 0 && port <= 65535) || port > std::floor(port)) return static_cast<std::int32_t>(gm_enums::ProfilerError::InvalidArgument);
    if (gmprofiler::link_started()) return 0;
    profiler().start(network, static_cast<int>(port));
    // Tracy opens the port on its own thread, within a few milliseconds
    for (int i = 0; i < 300 && gmprofiler::link_listening() == 0; ++i) std::this_thread::sleep_for(std::chrono::milliseconds(1));
    if (gmprofiler::link_listening() == 1) return 0;
    profiler().stop();
    return static_cast<std::int32_t>(gm_enums::ProfilerError::NoPort);
}
bool __profiler_define(std::string_view name, double colour, std::string_view group, bool idle)
{
    return profiler().define(name, rgb(colour), group, idle);
}
bool __profiler_plot_style(std::string_view name, double kind, double look, double colour)
{
    const int l = whole(look, 0, 3); // 1 = steps, 2 = filled
    if (!(kind >= 0 && kind <= 2)) return false;
    return profiler().plot_config(name, static_cast<int>(kind), (l & 1) != 0, (l & 2) != 0, rgb(colour));
}
void __profiler_message(std::string_view text, double colour, double severity)
{
    profiler().message(text, rgb(colour), whole(severity, 0, 5));
}
std::string __profiler_zones(double most) { return profiler().zones_json(whole(most, 0, 100000)); }
std::string __profiler_spans(double which) { return profiler().frame_json(which > 0 ? 1 : 0); }
std::string __profiler_problems() { return profiler().problems(); }
bool __profiler_record_start(double seconds) { return profiler().record_start(seconds); }
double __profiler_record_build(std::string_view title) { return profiler().record_build(title); }
std::string __profiler_record_part(double index) { return profiler().record_part(whole(index, -1, 1000000)); }
bool __profiler_download(std::string_view) { return false; }

bool __profiler_image(GMBuffer pixels, double width, double height, bool flip)
{
    if (!gmprofiler::link_connected() || !(width >= 4 && width <= 1024 && height >= 4 && height <= 1024)) return false;
    const int w = static_cast<int>(width), h = static_cast<int>(height);
    if (w % 4 != 0 || h % 4 != 0 || pixels.length() < static_cast<std::uint64_t>(w) * static_cast<std::uint64_t>(h) * 4) return false;
    gmprofiler::link_image(pixels.data(), w, h, flip);
    return true;
}

void __profiler_reset() { profiler().reset(); }
