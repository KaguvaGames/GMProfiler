// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum ProfilerError
{
    Ok = 0,
    ReleaseBuild = -1,
    NoPort = -2,
    InvalidArgument = -3,
    NothingRecorded = -4,
    FileError = -5,
    NotOnThisPlatform = -6
}

enum ProfilerPlot
{
    Number = 0,
    Memory = 1,
    Percent = 2
}

enum ProfilerSeverity
{
    Trace = 0,
    Debug = 1,
    Info = 2,
    Warning = 3,
    Error = 4,
    Fatal = 5
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function profiler_begin (no wrapper is required)


// Skipping function profiler_begin_at (no wrapper is required)


// Skipping function profiler_end (no wrapper is required)


// Skipping function profiler_end_at (no wrapper is required)


// Skipping function profiler_text (no wrapper is required)


// Skipping function profiler_value (no wrapper is required)


// Skipping function profiler_colour (no wrapper is required)


// Skipping function profiler_frame (no wrapper is required)


// Skipping function profiler_frame_named (no wrapper is required)


// Skipping function profiler_plot (no wrapper is required)


// Skipping function profiler_info (no wrapper is required)


// Skipping function profiler_stop (no wrapper is required)


// Skipping function profiler_is_running (no wrapper is required)


// Skipping function profiler_is_connected (no wrapper is required)


// Skipping function profiler_is_active (no wrapper is required)


// Skipping function profiler_get_port (no wrapper is required)


// Skipping function profiler_get_depth (no wrapper is required)


// Skipping function profiler_get_memory (no wrapper is required)


// Skipping function profiler_get_version (no wrapper is required)


// Skipping function profiler_get_tracy_version (no wrapper is required)


// Skipping function profiler_stats_enable (no wrapper is required)


// Skipping function profiler_stats_enabled (no wrapper is required)


// Skipping function profiler_get_zone_ms (no wrapper is required)


// Skipping function profiler_get_frame_ms (no wrapper is required)


// Skipping function profiler_get_busy_ms (no wrapper is required)


// Skipping function profiler_record_stop (no wrapper is required)


// Skipping function profiler_record_clear (no wrapper is required)


// Skipping function profiler_is_recording (no wrapper is required)


// Skipping function profiler_record_length (no wrapper is required)


// Skipping function __profiler_start (no wrapper is required)


// Skipping function __profiler_define (no wrapper is required)


// Skipping function __profiler_plot_style (no wrapper is required)


// Skipping function __profiler_message (no wrapper is required)


// Skipping function __profiler_zones (no wrapper is required)


// Skipping function __profiler_spans (no wrapper is required)


// Skipping function __profiler_problems (no wrapper is required)


// Skipping function __profiler_record_start (no wrapper is required)


// Skipping function __profiler_record_build (no wrapper is required)


// Skipping function __profiler_record_part (no wrapper is required)


// Skipping function __profiler_download (no wrapper is required)


/**
 * @param {Id.Buffer} _pixels
 * @param {Real} _width
 * @param {Real} _height
 * @param {Bool} _flip
 * @returns {Bool}
 */
function __profiler_image(_pixels, _width, _height, _flip)
{
    var __available__ = __GMProfiler_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _pixels, type: Buffer
    if (!buffer_exists(_pixels)) show_error($"{_GMFUNCTION_} :: _pixels expected Id.Buffer", true);
    __GMProfiler_queue_buffer(buffer_get_address(_pixels), buffer_get_size(_pixels));

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _flip, type: Bool
    if (!is_bool(_flip)) show_error($"{_GMFUNCTION_} :: _flip expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _flip);

    var __return_value__ = ____profiler_image(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function __profiler_reset (no wrapper is required)


/// @ignore
function __GMProfiler_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMProfiler_is_available()
{
    static __available__ = extension_exists("GMProfiler");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export ProfilerError, ProfilerPlot, ProfilerSeverity, __profiler_image
