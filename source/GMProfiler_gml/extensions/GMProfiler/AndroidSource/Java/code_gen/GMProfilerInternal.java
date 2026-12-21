package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMProfilerBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMProfilerInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMProfiler_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMProfiler_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__profiler_begin(String name)
    {
        return __EXT_JNI__profiler_begin(name);
    }
    public double __EXT_NATIVE__profiler_begin_at(String function_name, String file, double line)
    {
        return __EXT_JNI__profiler_begin_at(function_name, file, line);
    }
    public double __EXT_NATIVE__profiler_end()
    {
        return __EXT_JNI__profiler_end();
    }
    public double __EXT_NATIVE__profiler_end_at(double zone)
    {
        return __EXT_JNI__profiler_end_at(zone);
    }
    public double __EXT_NATIVE__profiler_text(String text)
    {
        return __EXT_JNI__profiler_text(text);
    }
    public double __EXT_NATIVE__profiler_value(double value)
    {
        return __EXT_JNI__profiler_value(value);
    }
    public double __EXT_NATIVE__profiler_colour(double colour)
    {
        return __EXT_JNI__profiler_colour(colour);
    }
    public double __EXT_NATIVE__profiler_frame()
    {
        return __EXT_JNI__profiler_frame();
    }
    public double __EXT_NATIVE__profiler_frame_named(String name)
    {
        return __EXT_JNI__profiler_frame_named(name);
    }
    public double __EXT_NATIVE__profiler_plot(String name, double value)
    {
        return __EXT_JNI__profiler_plot(name, value);
    }
    public double __EXT_NATIVE__profiler_info(String text)
    {
        return __EXT_JNI__profiler_info(text);
    }
    public double __EXT_NATIVE__profiler_stop()
    {
        return __EXT_JNI__profiler_stop();
    }
    public double __EXT_NATIVE__profiler_is_running()
    {
        return __EXT_JNI__profiler_is_running();
    }
    public double __EXT_NATIVE__profiler_is_connected()
    {
        return __EXT_JNI__profiler_is_connected();
    }
    public double __EXT_NATIVE__profiler_is_active()
    {
        return __EXT_JNI__profiler_is_active();
    }
    public double __EXT_NATIVE__profiler_get_port()
    {
        return __EXT_JNI__profiler_get_port();
    }
    public double __EXT_NATIVE__profiler_get_depth()
    {
        return __EXT_JNI__profiler_get_depth();
    }
    public double __EXT_NATIVE__profiler_get_memory()
    {
        return __EXT_JNI__profiler_get_memory();
    }
    public String __EXT_NATIVE__profiler_get_version()
    {
        return __EXT_JNI__profiler_get_version();
    }
    public String __EXT_NATIVE__profiler_get_tracy_version()
    {
        return __EXT_JNI__profiler_get_tracy_version();
    }
    public double __EXT_NATIVE__profiler_stats_enable(double enable)
    {
        return __EXT_JNI__profiler_stats_enable(enable);
    }
    public double __EXT_NATIVE__profiler_stats_enabled()
    {
        return __EXT_JNI__profiler_stats_enabled();
    }
    public double __EXT_NATIVE__profiler_get_zone_ms(String name)
    {
        return __EXT_JNI__profiler_get_zone_ms(name);
    }
    public double __EXT_NATIVE__profiler_get_frame_ms()
    {
        return __EXT_JNI__profiler_get_frame_ms();
    }
    public double __EXT_NATIVE__profiler_get_busy_ms()
    {
        return __EXT_JNI__profiler_get_busy_ms();
    }
    public double __EXT_NATIVE__profiler_record_stop()
    {
        return __EXT_JNI__profiler_record_stop();
    }
    public double __EXT_NATIVE__profiler_record_clear()
    {
        return __EXT_JNI__profiler_record_clear();
    }
    public double __EXT_NATIVE__profiler_is_recording()
    {
        return __EXT_JNI__profiler_is_recording();
    }
    public double __EXT_NATIVE__profiler_record_length()
    {
        return __EXT_JNI__profiler_record_length();
    }
    public double __EXT_NATIVE____profiler_start(double network, double port)
    {
        return __EXT_JNI____profiler_start(network, port);
    }
    public double __EXT_NATIVE____profiler_define(String name, double colour, String group, double idle)
    {
        return __EXT_JNI____profiler_define(name, colour, group, idle);
    }
    public double __EXT_NATIVE____profiler_plot_style(String name, double kind, double look, double colour)
    {
        return __EXT_JNI____profiler_plot_style(name, kind, look, colour);
    }
    public double __EXT_NATIVE____profiler_message(String text, double colour, double severity)
    {
        return __EXT_JNI____profiler_message(text, colour, severity);
    }
    public String __EXT_NATIVE____profiler_zones(double most)
    {
        return __EXT_JNI____profiler_zones(most);
    }
    public String __EXT_NATIVE____profiler_spans(double which)
    {
        return __EXT_JNI____profiler_spans(which);
    }
    public String __EXT_NATIVE____profiler_problems()
    {
        return __EXT_JNI____profiler_problems();
    }
    public double __EXT_NATIVE____profiler_record_start(double seconds)
    {
        return __EXT_JNI____profiler_record_start(seconds);
    }
    public double __EXT_NATIVE____profiler_record_build(String title)
    {
        return __EXT_JNI____profiler_record_build(title);
    }
    public String __EXT_NATIVE____profiler_record_part(double index)
    {
        return __EXT_JNI____profiler_record_part(index);
    }
    public double __EXT_NATIVE____profiler_download(String file)
    {
        return __EXT_JNI____profiler_download(file);
    }
    public double __EXT_NATIVE____profiler_image(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____profiler_image(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____profiler_reset()
    {
        return __EXT_JNI____profiler_reset();
    }
}