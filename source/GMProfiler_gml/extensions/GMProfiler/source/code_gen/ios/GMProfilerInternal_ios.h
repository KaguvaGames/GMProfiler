// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMProfilerInternal : NSObject
- (double)__EXT_NATIVE__profiler_begin:(char*)name;
- (double)__EXT_NATIVE__profiler_begin_at:(char*)function_name arg1:(char*)file arg2:(double)line;
- (double)__EXT_NATIVE__profiler_end;
- (double)__EXT_NATIVE__profiler_end_at:(double)zone;
- (double)__EXT_NATIVE__profiler_text:(char*)text;
- (double)__EXT_NATIVE__profiler_value:(double)value;
- (double)__EXT_NATIVE__profiler_colour:(double)colour;
- (double)__EXT_NATIVE__profiler_frame;
- (double)__EXT_NATIVE__profiler_frame_named:(char*)name;
- (double)__EXT_NATIVE__profiler_plot:(char*)name arg1:(double)value;
- (double)__EXT_NATIVE__profiler_info:(char*)text;
- (double)__EXT_NATIVE__profiler_stop;
- (double)__EXT_NATIVE__profiler_is_running;
- (double)__EXT_NATIVE__profiler_is_connected;
- (double)__EXT_NATIVE__profiler_is_active;
- (double)__EXT_NATIVE__profiler_get_port;
- (double)__EXT_NATIVE__profiler_get_depth;
- (double)__EXT_NATIVE__profiler_get_memory;
- (char*)__EXT_NATIVE__profiler_get_version;
- (char*)__EXT_NATIVE__profiler_get_tracy_version;
- (double)__EXT_NATIVE__profiler_stats_enable:(double)enable;
- (double)__EXT_NATIVE__profiler_stats_enabled;
- (double)__EXT_NATIVE__profiler_get_zone_ms:(char*)name;
- (double)__EXT_NATIVE__profiler_get_frame_ms;
- (double)__EXT_NATIVE__profiler_get_busy_ms;
- (double)__EXT_NATIVE__profiler_record_stop;
- (double)__EXT_NATIVE__profiler_record_clear;
- (double)__EXT_NATIVE__profiler_is_recording;
- (double)__EXT_NATIVE__profiler_record_length;
- (double)__EXT_NATIVE____profiler_start:(double)network arg1:(double)port;
- (double)__EXT_NATIVE____profiler_define:(char*)name arg1:(double)colour arg2:(char*)group arg3:(double)idle;
- (double)__EXT_NATIVE____profiler_plot_style:(char*)name arg1:(double)kind arg2:(double)look arg3:(double)colour;
- (double)__EXT_NATIVE____profiler_message:(char*)text arg1:(double)colour arg2:(double)severity;
- (char*)__EXT_NATIVE____profiler_zones:(double)most;
- (char*)__EXT_NATIVE____profiler_spans:(double)which;
- (char*)__EXT_NATIVE____profiler_problems;
- (double)__EXT_NATIVE____profiler_record_start:(double)seconds;
- (double)__EXT_NATIVE____profiler_record_build:(char*)title;
- (char*)__EXT_NATIVE____profiler_record_part:(double)index;
- (double)__EXT_NATIVE____profiler_download:(char*)file;
- (double)__EXT_NATIVE____profiler_image:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____profiler_reset;
- (double)__EXT_NATIVE__GMProfiler_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

