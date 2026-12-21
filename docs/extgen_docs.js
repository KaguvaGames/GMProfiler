/**
 * @function_partial profiler_begin
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_begin_at
 * @param {String} function_name
 * @param {String} file
 * @param {Real} line
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_end
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_end_at
 * @param {Real} zone
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_text
 * @param {String} text
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_value
 * @param {Real} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_colour
 * @param {Real} colour
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_frame
 * @function_end
 */

/**
 * @function_partial profiler_frame_named
 * @param {String} name
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_plot
 * @param {String} name
 * @param {Real} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_info
 * @param {String} text
 * @function_end
 */

/**
 * @function_partial profiler_stop
 * @function_end
 */

/**
 * @function_partial profiler_is_running
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_is_connected
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_is_active
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_get_port
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_get_depth
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_get_memory
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial profiler_get_tracy_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial profiler_stats_enable
 * @param {Bool} enable
 * @function_end
 */

/**
 * @function_partial profiler_stats_enabled
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_get_zone_ms
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_get_frame_ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_get_busy_ms
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial profiler_record_stop
 * @function_end
 */

/**
 * @function_partial profiler_record_clear
 * @function_end
 */

/**
 * @function_partial profiler_is_recording
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial profiler_record_length
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __profiler_start
 * @param {Bool} network
 * @param {Real} port
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __profiler_define
 * @param {String} name
 * @param {Real} colour
 * @param {String} group
 * @param {Bool} idle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __profiler_plot_style
 * @param {String} name
 * @param {Real} kind
 * @param {Real} look
 * @param {Real} colour
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __profiler_message
 * @param {String} text
 * @param {Real} colour
 * @param {Real} severity
 * @function_end
 */

/**
 * @function_partial __profiler_zones
 * @param {Real} most
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __profiler_spans
 * @param {Real} which
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __profiler_problems
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __profiler_record_start
 * @param {Real} seconds
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __profiler_record_build
 * @param {String} title
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __profiler_record_part
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __profiler_download
 * @param {String} file
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __profiler_image
 * @param {Buffer} pixels
 * @param {Real} width
 * @param {Real} height
 * @param {Bool} flip
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __profiler_reset
 * @function_end
 */

/**
 * @enum_partial ProfilerError
 * @member Ok
 * @member ReleaseBuild
 * @member NoPort
 * @member InvalidArgument
 * @member NothingRecorded
 * @member FileError
 * @member NotOnThisPlatform
 * @enum_end
 */

/**
 * @enum_partial ProfilerPlot
 * @member Number
 * @member Memory
 * @member Percent
 * @enum_end
 */

/**
 * @enum_partial ProfilerSeverity
 * @member Trace
 * @member Debug
 * @member Info
 * @member Warning
 * @member Error
 * @member Fatal
 * @enum_end
 */

