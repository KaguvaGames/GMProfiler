// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class ProfilerError : std::int32_t
    {
        Ok = 0,
        ReleaseBuild = -1,
        NoPort = -2,
        InvalidArgument = -3,
        NothingRecorded = -4,
        FileError = -5,
        NotOnThisPlatform = -6
    };

    enum class ProfilerPlot : std::int32_t
    {
        Number = 0,
        Memory = 1,
        Percent = 2
    };

    enum class ProfilerSeverity : std::int32_t
    {
        Trace = 0,
        Debug = 1,
        Info = 2,
        Warning = 3,
        Error = 4,
        Fatal = 5
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

double profiler_begin(std::string_view name);
double profiler_begin_at(std::string_view function_name, std::string_view file, double line);
bool profiler_end();
bool profiler_end_at(double zone);
bool profiler_text(std::string_view text);
bool profiler_value(double value);
bool profiler_colour(double colour);
void profiler_frame();
bool profiler_frame_named(std::string_view name);
bool profiler_plot(std::string_view name, double value);
void profiler_info(std::string_view text);
void profiler_stop();
bool profiler_is_running();
bool profiler_is_connected();
bool profiler_is_active();
double profiler_get_port();
double profiler_get_depth();
double profiler_get_memory();
std::string profiler_get_version();
std::string profiler_get_tracy_version();
void profiler_stats_enable(bool enable);
bool profiler_stats_enabled();
double profiler_get_zone_ms(std::string_view name);
double profiler_get_frame_ms();
double profiler_get_busy_ms();
void profiler_record_stop();
void profiler_record_clear();
bool profiler_is_recording();
double profiler_record_length();
std::int32_t __profiler_start(bool network, double port);
bool __profiler_define(std::string_view name, double colour, std::string_view group, bool idle);
bool __profiler_plot_style(std::string_view name, double kind, double look, double colour);
void __profiler_message(std::string_view text, double colour, double severity);
std::string __profiler_zones(double most);
std::string __profiler_spans(double which);
std::string __profiler_problems();
bool __profiler_record_start(double seconds);
double __profiler_record_build(std::string_view title);
std::string __profiler_record_part(double index);
bool __profiler_download(std::string_view file);
bool __profiler_image(gm::wire::GMBuffer pixels, double width, double height, bool flip);
void __profiler_reset();
