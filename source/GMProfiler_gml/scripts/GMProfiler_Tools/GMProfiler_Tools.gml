// GMProfiler, the part in GML: starting, the overlay, automatic zones, recordings. The rest of the functions (profiler_begin,
// profiler_end, profiler_plot...) are the extension's own. docs/GUIDE.md explains all of them.

// Off for the whole game: the functions of this script return at once, and PROFILE_BEGIN and the others do nothing. For one
// configuration only, add a line such as:  #macro Release:PROFILER_ON false
#macro PROFILER_ON true

// Zones that cost nothing while PROFILER_ON is false: not even their text is made.
//     PROFILE_BEGIN("Enemies");        PROFILE_FUNCTION;      <- the first line of a function: a zone with its name, file and line
//     ...                              ...
//     PROFILE_END();                   PROFILE_END();
#macro PROFILE_BEGIN if (!PROFILER_ON) {} else profiler_begin
#macro PROFILE_END if (!PROFILER_ON) {} else profiler_end
#macro PROFILE_FUNCTION if (!PROFILER_ON) {} else profiler_begin_at(_GMFUNCTION_, _GMFILE_, _GMLINE_)

// ------------------------------------------------------------------------------------------------------------------- start

/// @desc Opens the port for Tracy's viewer. In browsers it shows the zones in the browser's own tools instead (F12, Performance).
/// @param {Bool} [_network] false: only programs on this computer can connect. true: every device in the network can, without a password
/// @param {Real} [_port] 0 = the first free one from 8086 on, where the viewer looks for it
/// @param {Bool} [_in_release] a finished game (not started from GameMaker) opens no port unless this is true
/// @returns {Real} ProfilerError
function profiler_start(_network = false, _port = 0, _in_release = false)
{
    if (!PROFILER_ON || (GM_build_type == "exe" && !_in_release)) return ProfilerError.ReleaseBuild;
    if (!is_numeric(_port)) return ProfilerError.InvalidArgument;
    if (profiler_is_running()) return ProfilerError.Ok;
    static _told = false;
    if (!_told)
    {
        _told = true;
        profiler_info($"{game_display_name} {GM_version}, GameMaker {GM_runtime_version}, {code_is_compiled() ? "YYC" : "VM"}");
    }
    var _error = __profiler_start(_network ? 1 : 0, _port);
    if (_error == ProfilerError.Ok && os_browser == browser_not_a_browser)
    {
        show_debug_message($"GMProfiler: Tracy {profiler_get_tracy_version()} can connect on port {profiler_get_port()}, from {_network ? "every device in the network" : "this device only"}");
    }
    return _error;
}

// ------------------------------------------------------------------------------------------------------------------- zones

/// @desc Runs a function in a zone. The zone ends in any case, also when the function returns early or throws an error
/// @returns {Any} what the function returns
function profiler_zone(_name, _function, _colour = -1)
{
    if (!PROFILER_ON) return _function();
    var _zone = profiler_begin(_name), _result = undefined;
    if (_colour >= 0) profiler_colour(_colour);
    try
    {
        _result = _function();
    }
    finally
    {
        profiler_end_at(_zone);
    }
    return _result;
}

/// @desc The colour and the group of a zone, for every time it runs. Best before it runs for the first time
/// @param {String} _name
/// @param {Real} [_colour] 0 = the viewer picks one
/// @param {String} [_group]
/// @param {Bool} [_idle] it only waits: its time does not count as work
function profiler_define(_name, _colour = 0, _group = "", _idle = false)
{
    if (!PROFILER_ON) return false;
    return bool(__profiler_define(_name, _colour, _group, _idle ? 1 : 0));
}

/// @param {String} _text
/// @param {Real} [_colour]
/// @param {Real} [_severity] ProfilerSeverity
function profiler_message(_text, _colour = 0, _severity = ProfilerSeverity.Info)
{
    if (PROFILER_ON) __profiler_message(string(_text), _colour, _severity);
}

/// @desc How the viewer draws a plot
/// @param {String} _name
/// @param {Real} [_type] ProfilerPlot
/// @param {Bool} [_steps] the value stays until the next one, instead of a slope
/// @param {Bool} [_filled]
/// @param {Real} [_colour] 0 = the viewer picks one
function profiler_plot_style(_name, _type = ProfilerPlot.Number, _steps = false, _filled = true, _colour = 0)
{
    if (!PROFILER_ON) return false;
    return bool(__profiler_plot_style(_name, _type, (_steps ? 1 : 0) + (_filled ? 2 : 0), _colour));
}

// ------------------------------------------------------------------------------------------------ automatic zones and overlay

/// @desc Marks the frames, puts the events of every frame into zones, and plots fps, instances and memory. No other code needed
/// @param {Bool} [_enable]
/// @param {Bool} [_plots]
function profiler_auto(_enable = true, _plots = true)
{
    if (!PROFILER_ON) return;
    with (__profiler_object(_enable))
    {
        auto = _enable;
        plots = _enable && _plots;
        update();
    }
}

/// @desc The overlay in the game: frame graph, slowest zones, the slowest frame. Works on every platform
/// @param {Bool} [_show]
/// @param {Struct} [_options] left, top (GUI units), scale, zones (how many), alpha, font
function profiler_overlay(_show = true, _options = undefined)
{
    if (!PROFILER_ON) return;
    with (__profiler_object(_show))
    {
        if (is_struct(_options))
        {
            var _names = struct_get_names(options);
            for (var _i = 0; _i < array_length(_names); _i++)
            {
                var _new = struct_get(_options, _names[_i]);
                if (is_numeric(_new)) struct_set(options, _names[_i], _new);
                else if (_new != undefined && _names[_i] == "font") options.font = _new; // the reference of a font asset
            }
        }
        shown = _show;
        update();
    }
}
function profiler_overlay_visible()
{
    if (!PROFILER_ON || !instance_exists(obj_profiler)) return false;
    return obj_profiler.shown;
}

/// @desc Sends a small picture of the game to the viewer, once in so many frames. Costs time: the game waits for the graphics card
/// @param {Real} [_every] 0 = no pictures
function profiler_screenshots(_every = 10)
{
    if (!PROFILER_ON) return;
    with (__profiler_object(_every > 0))
    {
        picture_every = max(0, floor(_every));
        update();
    }
}

/// @desc Sends a picture of this surface to the viewer, for the frame that runs now
function profiler_frame_image(_surface, _width = 320)
{
    if (!PROFILER_ON || os_browser != browser_not_a_browser || !profiler_is_connected() || !surface_exists(_surface)) return false;
    static _pixels = -1;
    var _sw = surface_get_width(_surface), _sh = surface_get_height(_surface);
    var _w = clamp(_width div 4, 4, 160) * 4, _h = clamp(round(_w * _sh / _sw / 4), 1, 160) * 4; // Tracy wants multiples of 4
    var _small = surface_create(_w, _h);
    if (!surface_exists(_small)) return false;
    surface_set_target(_small);
    draw_clear(c_black);
    gpu_push_state();
    gpu_set_blendenable(false);
    gpu_set_tex_filter(true);
    draw_surface_stretched(_surface, 0, 0, _w, _h);
    gpu_pop_state();
    surface_reset_target();
    if (!buffer_exists(_pixels)) _pixels = buffer_create(_w * _h * 4, buffer_fixed, 1);
    if (buffer_get_size(_pixels) != _w * _h * 4) buffer_resize(_pixels, _w * _h * 4);
    buffer_get_surface(_pixels, _small, 0);
    surface_free(_small);
    return bool(__profiler_image(_pixels, _w, _h, false));
}

/// The object behind the overlay and the automatic zones, made when it is needed. Windows draws nothing beyond depth -16000
function __profiler_object(_make)
{
    if (!instance_exists(obj_profiler) && _make) instance_create_depth(0, 0, -15000, obj_profiler);
    return instance_exists(obj_profiler) ? obj_profiler.id : noone;
}

// -------------------------------------------------------------------------------------------------------------- statistics

/// @desc The zones of the last half second, the ones with the most work of their own first. Needs the overlay or profiler_stats_enable(true)
/// @returns {Array<Struct>} name, group, colour, idle, ms and self_ms (per frame), max_ms (worst frame), calls (per frame)
function profiler_get_zones(_most = 20)
{
    if (!PROFILER_ON) return [];
    var _zones = json_parse(__profiler_zones(_most));
    for (var _i = 0; _i < array_length(_zones); _i++) __profiler_colours(_zones[_i]);
    return _zones;
}

/// @desc One frame, zone by zone
/// @param {Bool} [_slowest] true: the one with the most work in the last seconds. false: the last one
/// @returns {Struct} ms, busy_ms, spans: an array of name, colour, idle, level, at, ms
function profiler_get_frame(_slowest = false)
{
    if (!PROFILER_ON) return { ms: 0, busy_ms: 0, spans: [] };
    var _frame = json_parse(__profiler_spans(_slowest ? 1 : 0));
    for (var _i = 0; _i < array_length(_frame.spans); _i++) __profiler_colours(_frame.spans[_i]);
    return _frame;
}

/// @desc Mistakes since the last call, such as zones that were not closed
/// @returns {Array<Struct>} text, count
function profiler_get_problems()
{
    return PROFILER_ON ? json_parse(__profiler_problems()) : [];
}

/// @desc The zones as a table, for the output window or a file
/// @returns {String}
function profiler_report(_most = 20)
{
    var _zones = profiler_get_zones(_most), _text = "      self       all       max     calls  zone (milliseconds per frame)\n";
    for (var _i = 0; _i < array_length(_zones); _i++)
    {
        var _z = _zones[_i];
        _text += string_format(_z.self_ms, 6, 3) + string_format(_z.ms, 6, 3) + string_format(_z.max_ms, 6, 3) + string_format(_z.calls, 8, 1) + "  " + _z.name + "\n";
    }
    return _text;
}

/// 0xRRGGBB, as Tracy has it, to GameMaker's colour; and one from the name for zones without a colour
function __profiler_colours(_zone)
{
    static _some = [ #5cc8ff, #ffb454, #7bdc9a, #c39bff, #ff8f7a, #f3e36b, #6fe0d2, #f59ac4, #9db4ff, #b8d86b];
    var _c = _zone.colour;
    if (_c != 0)
    {
        _zone.colour = make_colour_rgb((_c >> 16) & 255, (_c >> 8) & 255, _c & 255);
        return;
    }
    if (_zone.idle)
    {
        _zone.colour = #465066;
        return;
    }
    var _sum = 0, _n = min(string_length(_zone.name), 40);
    for (var _i = 1; _i <= _n; _i++) _sum = (_sum * 31 + ord(string_char_at(_zone.name, _i))) mod 65521;
    _zone.colour = _some[_sum mod 10];
}

// -------------------------------------------------------------------------------------------------------------- recordings

/// @desc Records everything, and keeps the last seconds. Needs no viewer, and works on every platform
/// @param {Real} [_seconds] up to 3600
/// @returns {Real} ProfilerError
function profiler_record_start(_seconds = 10)
{
    if (!PROFILER_ON) return ProfilerError.ReleaseBuild;
    if (!is_numeric(_seconds)) return ProfilerError.InvalidArgument;
    return __profiler_record_start(_seconds) ? ProfilerError.Ok : ProfilerError.InvalidArgument;
}

/// @desc The recording as a text in Chrome's trace format, in a new buffer: delete it when you are done. undefined when there is none
/// @returns {Id.Buffer}
function profiler_record_get_buffer()
{
    if (!PROFILER_ON) return undefined;
    var _parts = __profiler_record_build(game_display_name);
    if (_parts == 0) return undefined;
    var _buffer = buffer_create(1024, buffer_grow, 1);
    for (var _i = 0; _i < _parts; _i++) buffer_write(_buffer, buffer_text, __profiler_record_part(_i));
    return _buffer;
}

/// @desc Writes the recording into a file: tracy-import-chrome, ui.perfetto.dev and chrome://tracing read it. In browsers it is a download
/// @returns {Real} ProfilerError
function profiler_record_save(_file = "profile.json")
{
    if (!PROFILER_ON) return ProfilerError.ReleaseBuild;
    if (!is_string(_file) || _file == "") return ProfilerError.InvalidArgument;
    if (os_browser != browser_not_a_browser)
    {
        if (__profiler_record_build(game_display_name) == 0) return ProfilerError.NothingRecorded;
        return __profiler_download(filename_name(_file)) ? ProfilerError.Ok : ProfilerError.FileError;
    }
    var _buffer = profiler_record_get_buffer();
    if (_buffer == undefined) return ProfilerError.NothingRecorded;
    var _size = buffer_tell(_buffer);
    if (file_exists(_file)) file_delete(_file);
    buffer_save_ext(_buffer, _file, 0, _size);
    buffer_delete(_buffer);
    return file_exists(_file) ? ProfilerError.Ok : ProfilerError.FileError;
}

/// @returns {String} a ProfilerError in words
function profiler_error_text(_error)
{
    switch (_error)
    {
        case ProfilerError.Ok: return "ok";
        case ProfilerError.ReleaseBuild: return "switched off in this build";
        case ProfilerError.NoPort: return "no port could be opened";
        case ProfilerError.InvalidArgument: return "wrong argument";
        case ProfilerError.NothingRecorded: return "nothing was recorded";
        case ProfilerError.FileError: return "the file could not be written";
        case ProfilerError.NotOnThisPlatform: return "not possible on this platform";
    }
    return "unknown error";
}
