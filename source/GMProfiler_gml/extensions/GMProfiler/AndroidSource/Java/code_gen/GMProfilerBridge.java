package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMProfilerBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMProfiler");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMProfiler_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__profiler_begin(String name);
    public static native double __EXT_JNI__profiler_begin_at(String function_name, String file, double line);
    public static native double __EXT_JNI__profiler_end();
    public static native double __EXT_JNI__profiler_end_at(double zone);
    public static native double __EXT_JNI__profiler_text(String text);
    public static native double __EXT_JNI__profiler_value(double value);
    public static native double __EXT_JNI__profiler_colour(double colour);
    public static native double __EXT_JNI__profiler_frame();
    public static native double __EXT_JNI__profiler_frame_named(String name);
    public static native double __EXT_JNI__profiler_plot(String name, double value);
    public static native double __EXT_JNI__profiler_info(String text);
    public static native double __EXT_JNI__profiler_stop();
    public static native double __EXT_JNI__profiler_is_running();
    public static native double __EXT_JNI__profiler_is_connected();
    public static native double __EXT_JNI__profiler_is_active();
    public static native double __EXT_JNI__profiler_get_port();
    public static native double __EXT_JNI__profiler_get_depth();
    public static native double __EXT_JNI__profiler_get_memory();
    public static native String __EXT_JNI__profiler_get_version();
    public static native String __EXT_JNI__profiler_get_tracy_version();
    public static native double __EXT_JNI__profiler_stats_enable(double enable);
    public static native double __EXT_JNI__profiler_stats_enabled();
    public static native double __EXT_JNI__profiler_get_zone_ms(String name);
    public static native double __EXT_JNI__profiler_get_frame_ms();
    public static native double __EXT_JNI__profiler_get_busy_ms();
    public static native double __EXT_JNI__profiler_record_stop();
    public static native double __EXT_JNI__profiler_record_clear();
    public static native double __EXT_JNI__profiler_is_recording();
    public static native double __EXT_JNI__profiler_record_length();
    public static native double __EXT_JNI____profiler_start(double network, double port);
    public static native double __EXT_JNI____profiler_define(String name, double colour, String group, double idle);
    public static native double __EXT_JNI____profiler_plot_style(String name, double kind, double look, double colour);
    public static native double __EXT_JNI____profiler_message(String text, double colour, double severity);
    public static native String __EXT_JNI____profiler_zones(double most);
    public static native String __EXT_JNI____profiler_spans(double which);
    public static native String __EXT_JNI____profiler_problems();
    public static native double __EXT_JNI____profiler_record_start(double seconds);
    public static native double __EXT_JNI____profiler_record_build(String title);
    public static native String __EXT_JNI____profiler_record_part(double index);
    public static native double __EXT_JNI____profiler_download(String file);
    public static native double __EXT_JNI____profiler_image(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____profiler_reset();
}