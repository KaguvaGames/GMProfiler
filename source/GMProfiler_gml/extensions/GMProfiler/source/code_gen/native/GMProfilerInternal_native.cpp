// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMProfilerInternal_native.h"
#include "GMProfilerInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMProfiler_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE__profiler_begin(char* name)
{
    auto&& __result = profiler_begin(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_begin_at(char* function_name, char* file, double line)
{
    auto&& __result = profiler_begin_at(function_name, file, static_cast<double>(line));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_end()
{
    auto&& __result = profiler_end();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_end_at(double zone)
{
    auto&& __result = profiler_end_at(static_cast<double>(zone));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_text(char* text)
{
    auto&& __result = profiler_text(text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_value(double value)
{
    auto&& __result = profiler_value(static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_colour(double colour)
{
    auto&& __result = profiler_colour(static_cast<double>(colour));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_frame()
{
    profiler_frame();
    return 0;
}

GMEXPORT double __EXT_NATIVE__profiler_frame_named(char* name)
{
    auto&& __result = profiler_frame_named(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_plot(char* name, double value)
{
    auto&& __result = profiler_plot(name, static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_info(char* text)
{
    profiler_info(text);
    return 0;
}

GMEXPORT double __EXT_NATIVE__profiler_stop()
{
    profiler_stop();
    return 0;
}

GMEXPORT double __EXT_NATIVE__profiler_is_running()
{
    auto&& __result = profiler_is_running();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_is_connected()
{
    auto&& __result = profiler_is_connected();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_is_active()
{
    auto&& __result = profiler_is_active();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_get_port()
{
    auto&& __result = profiler_get_port();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_get_depth()
{
    auto&& __result = profiler_get_depth();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_get_memory()
{
    auto&& __result = profiler_get_memory();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__profiler_get_version()
{
    static std::string __result;
    __result = profiler_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__profiler_get_tracy_version()
{
    static std::string __result;
    __result = profiler_get_tracy_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__profiler_stats_enable(double enable)
{
    profiler_stats_enable(static_cast<bool>(enable));
    return 0;
}

GMEXPORT double __EXT_NATIVE__profiler_stats_enabled()
{
    auto&& __result = profiler_stats_enabled();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_get_zone_ms(char* name)
{
    auto&& __result = profiler_get_zone_ms(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_get_frame_ms()
{
    auto&& __result = profiler_get_frame_ms();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_get_busy_ms()
{
    auto&& __result = profiler_get_busy_ms();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_record_stop()
{
    profiler_record_stop();
    return 0;
}

GMEXPORT double __EXT_NATIVE__profiler_record_clear()
{
    profiler_record_clear();
    return 0;
}

GMEXPORT double __EXT_NATIVE__profiler_is_recording()
{
    auto&& __result = profiler_is_recording();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__profiler_record_length()
{
    auto&& __result = profiler_record_length();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_start(double network, double port)
{
    auto&& __result = __profiler_start(static_cast<bool>(network), static_cast<double>(port));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_define(char* name, double colour, char* group, double idle)
{
    auto&& __result = __profiler_define(name, static_cast<double>(colour), group, static_cast<bool>(idle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_plot_style(char* name, double kind, double look, double colour)
{
    auto&& __result = __profiler_plot_style(name, static_cast<double>(kind), static_cast<double>(look), static_cast<double>(colour));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_message(char* text, double colour, double severity)
{
    __profiler_message(text, static_cast<double>(colour), static_cast<double>(severity));
    return 0;
}

GMEXPORT char* __EXT_NATIVE____profiler_zones(double most)
{
    static std::string __result;
    __result = __profiler_zones(static_cast<double>(most));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____profiler_spans(double which)
{
    static std::string __result;
    __result = __profiler_spans(static_cast<double>(which));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE____profiler_problems()
{
    static std::string __result;
    __result = __profiler_problems();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____profiler_record_start(double seconds)
{
    auto&& __result = __profiler_record_start(static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_record_build(char* title)
{
    auto&& __result = __profiler_record_build(title);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____profiler_record_part(double index)
{
    static std::string __result;
    __result = __profiler_record_part(static_cast<double>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____profiler_download(char* file)
{
    auto&& __result = __profiler_download(file);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_image(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: pixels, type: Buffer
    gm::wire::GMBuffer pixels = __buffer_queue.front();
    __buffer_queue.pop();

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: flip, type: Bool
    bool flip = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __profiler_image(pixels, width, height, flip);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____profiler_reset()
{
    __profiler_reset();
    return 0;
}

