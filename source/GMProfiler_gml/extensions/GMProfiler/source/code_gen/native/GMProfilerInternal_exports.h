// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMProfiler_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT double __EXT_NATIVE__profiler_begin(char* name);
GMEXPORT double __EXT_NATIVE__profiler_begin_at(char* function_name, char* file, double line);
GMEXPORT double __EXT_NATIVE__profiler_end();
GMEXPORT double __EXT_NATIVE__profiler_end_at(double zone);
GMEXPORT double __EXT_NATIVE__profiler_text(char* text);
GMEXPORT double __EXT_NATIVE__profiler_value(double value);
GMEXPORT double __EXT_NATIVE__profiler_colour(double colour);
GMEXPORT double __EXT_NATIVE__profiler_frame();
GMEXPORT double __EXT_NATIVE__profiler_frame_named(char* name);
GMEXPORT double __EXT_NATIVE__profiler_plot(char* name, double value);
GMEXPORT double __EXT_NATIVE__profiler_info(char* text);
GMEXPORT double __EXT_NATIVE__profiler_stop();
GMEXPORT double __EXT_NATIVE__profiler_is_running();
GMEXPORT double __EXT_NATIVE__profiler_is_connected();
GMEXPORT double __EXT_NATIVE__profiler_is_active();
GMEXPORT double __EXT_NATIVE__profiler_get_port();
GMEXPORT double __EXT_NATIVE__profiler_get_depth();
GMEXPORT double __EXT_NATIVE__profiler_get_memory();
GMEXPORT char* __EXT_NATIVE__profiler_get_version();
GMEXPORT char* __EXT_NATIVE__profiler_get_tracy_version();
GMEXPORT double __EXT_NATIVE__profiler_stats_enable(double enable);
GMEXPORT double __EXT_NATIVE__profiler_stats_enabled();
GMEXPORT double __EXT_NATIVE__profiler_get_zone_ms(char* name);
GMEXPORT double __EXT_NATIVE__profiler_get_frame_ms();
GMEXPORT double __EXT_NATIVE__profiler_get_busy_ms();
GMEXPORT double __EXT_NATIVE__profiler_record_stop();
GMEXPORT double __EXT_NATIVE__profiler_record_clear();
GMEXPORT double __EXT_NATIVE__profiler_is_recording();
GMEXPORT double __EXT_NATIVE__profiler_record_length();
GMEXPORT double __EXT_NATIVE____profiler_start(double network, double port);
GMEXPORT double __EXT_NATIVE____profiler_define(char* name, double colour, char* group, double idle);
GMEXPORT double __EXT_NATIVE____profiler_plot_style(char* name, double kind, double look, double colour);
GMEXPORT double __EXT_NATIVE____profiler_message(char* text, double colour, double severity);
GMEXPORT char* __EXT_NATIVE____profiler_zones(double most);
GMEXPORT char* __EXT_NATIVE____profiler_spans(double which);
GMEXPORT char* __EXT_NATIVE____profiler_problems();
GMEXPORT double __EXT_NATIVE____profiler_record_start(double seconds);
GMEXPORT double __EXT_NATIVE____profiler_record_build(char* title);
GMEXPORT char* __EXT_NATIVE____profiler_record_part(double index);
GMEXPORT double __EXT_NATIVE____profiler_download(char* file);
GMEXPORT double __EXT_NATIVE____profiler_image(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____profiler_reset();

