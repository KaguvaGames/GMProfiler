/// @desc GMProfiler's own object: it marks the frames, puts the events into zones, plots, and draws the overlay.
// Made by profiler_auto, profiler_overlay and profiler_screenshots (GMProfiler_Tools). Don't put it into a room.
auto = false;
plots = false;
shown = false;
picture_every = 0;
options = { left: 12, top: 12, scale: 0, zones: 10, alpha: 0.9, font: fnt_profiler };

zone = 0; // the handle of the event zone that is open
frames = 0;
stats_mine = false;
next_plot = 0;
next_look = 0;
notes = []; // mistakes of the last seconds: [text, until when]

panel = -1;
panel_w = 460;
panel_h = 0;
next_paint = 0;
graph = -1;
graph_w = 222;
graph_h = 56;
column = 0;

profiler_define("Step events", #5cc8ff, "GameMaker");
profiler_define("Draw events", #7bdc9a, "GameMaker");
profiler_define("GUI events", #c39bff, "GameMaker");
profiler_define("Between frames", #465066, "GameMaker", true);
profiler_define("GMProfiler overlay", #8b9ab5, "GMProfiler");
profiler_plot_style("fps", ProfilerPlot.Number, false, true, #7bdc9a);
profiler_plot_style("instances", ProfilerPlot.Number, true, true, #ffb454);
profiler_plot_style("memory", ProfilerPlot.Memory, true, true, #5cc8ff);

/// After a change of auto, shown or picture_every
update = function()
{
    if (shown && !profiler_stats_enabled())
    {
        profiler_stats_enable(true);
        stats_mine = true;
    }
    else if (!shown && stats_mine)
    {
        profiler_stats_enable(false);
        stats_mine = false;
    }
    if (!auto && !shown && picture_every == 0) instance_destroy();
};

next_zone = function(_name)
{
    if (zone != 0) profiler_end_at(zone);
    zone = _name == "" ? 0 : profiler_begin(_name);
};

look = function()
{
    // zones that were not closed, and the like
    var _found = profiler_get_problems();
    for (var _i = 0; _i < array_length(_found); _i++)
    {
        var _known = false;
        for (var _k = 0; _k < array_length(notes); _k++)
        {
            if (notes[_k][0] != _found[_i].text) continue;
            _known = true;
            notes[_k][1] = current_time + 10000;
        }
        if (_known) continue;
        array_push(notes, [_found[_i].text, current_time + 10000]);
        show_debug_message("GMProfiler: " + _found[_i].text);
    }
    for (var _k = array_length(notes) - 1; _k >= 0; _k--) if (notes[_k][1] < current_time) array_delete(notes, _k, 1);
};

write = function(_x, _y, _text, _colour, _align = fa_left, _size = 0.5)
{
    draw_set_halign(_align);
    draw_text_transformed_colour(_x, _y, _text, _size, _size, 0, _colour, _colour, _colour, _colour, 1);
};
box = function(_x, _y, _w, _h, _colour)
{
    draw_sprite_stretched_ext(spr_profiler, 0, _x, _y, _w, _h, _colour, 1);
};

/// One more column of the frame graph. It is a ring, so that only one column is drawn in a frame
paint_graph = function()
{
    if (!surface_exists(graph))
    {
        graph = surface_create(graph_w, graph_h);
        surface_set_target(graph);
        draw_clear(#1b2230);
        surface_reset_target();
    }
    var _goal = 1000 / max(1, game_get_speed(gamespeed_fps)), _all = profiler_get_frame_ms(), _work = profiler_get_busy_ms();
    var _a = min(graph_h, _all / _goal * graph_h / 2), _w = min(graph_h, _work / _goal * graph_h / 2);
    surface_set_target(graph);
    box(column, 0, 1, graph_h, #1b2230);
    box(column, graph_h - _a, 1, _a, #38445c);
    box(column, graph_h - _w, 1, _w, _work > _goal ? #ff6b6b : (_work > _goal * 0.7 ? #ffb454 : #7bdc9a));
    surface_reset_target();
    column = (column + 1) mod graph_w;
};

/// The rest changes four times in a second
paint_panel = function(_scale)
{
    var _zones = profiler_get_zones(options.zones), _slow = profiler_get_frame(true), _n = array_length(_zones), _spans = _slow.spans;
    var _levels = 1, _soft = #8b9ab5, _text = #e8eef8;
    for (var _i = 0; _i < array_length(_spans); _i++) _levels = max(_levels, min(6, _spans[_i].level + 1));
    var _h = 148 + options.zones * 17 + _levels * 16 + min(3, array_length(notes)) * 17;
    panel_h = _h;
    var _pw = ceil(panel_w * _scale), _ph = ceil(_h * _scale);
    if (surface_exists(panel) && (surface_get_width(panel) != _pw || surface_get_height(panel) != _ph)) surface_free(panel);
    if (!surface_exists(panel)) panel = surface_create(_pw, _ph);
    if (!surface_exists(panel)) return;
    surface_set_target(panel);
    draw_clear(#12161f);
    var _before = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, _scale, _scale, 1));

    var _y = 84;
    write(8, _y, "zone", _soft);
    write(262, _y, "own ms", _soft, fa_right);
    write(330, _y, "all ms", _soft, fa_right);
    write(394, _y, "worst", _soft, fa_right);
    write(452, _y, "calls", _soft, fa_right);
    _y += 18;
    for (var _i = 0; _i < _n; _i++)
    {
        var _z = _zones[_i], _name = _z.name;
        if (string_length(_name) > 24) _name = string_copy(_name, 1, 11) + ".." + string_copy(_name, string_length(_name) - 10, 11);
        box(8, _y + 4, 9, 9, _z.colour);
        var _c = _z.idle ? _soft : _text;
        write(22, _y, _name, _c);
        write(262, _y, string_format(_z.self_ms, 1, 2), _c, fa_right);
        write(330, _y, string_format(_z.ms, 1, 2), _c, fa_right);
        write(394, _y, string_format(_z.max_ms, 1, 2), _c, fa_right);
        write(452, _y, string_format(_z.calls, 1, _z.calls < 10 && frac(_z.calls) > 0.05 ? 1 : 0), _c, fa_right);
        _y += 17;
    }
    _y = 102 + options.zones * 17 + 4;
    write(8, _y, $"Slowest frame of the last seconds: {string_format(_slow.busy_ms, 1, 2)} ms of work", _soft);
    _y += 18;
    var _per = (panel_w - 16) / max(0.001, _slow.ms);
    for (var _i = 0; _i < min(400, array_length(_spans)); _i++)
    {
        var _s = _spans[_i], _w = _s.ms * _per;
        if (_s.level > 5 || _w < 0.5) continue;
        var _x = 8 + _s.at * _per, _letters = floor((_w - 4) / 7.9);
        box(_x, _y + _s.level * 16, max(1, _w - 1), 15, _s.colour);
        if (_letters >= 3) write(_x + 3, _y - 1 + _s.level * 16, string_copy(_s.name, 1, _letters), _s.idle ? _soft : #12161f);
    }
    _y += _levels * 16 + 3;
    var _state = "";
    if (os_browser != browser_not_a_browser) _state = profiler_is_running() ? "Marks for the browser's tools: on" : "Marks for the browser's tools: off";
    else if (profiler_is_connected()) _state = "Tracy: connected";
    else _state = profiler_is_running() ? $"Tracy: can connect on port {profiler_get_port()}" : "Tracy: off";
    if (profiler_is_recording()) _state += $"   Recording: {string_format(profiler_record_length(), 1, 1)} s";
    write(8, _y, _state, _soft);
    for (var _i = 0; _i < min(3, array_length(notes)); _i++)
    {
        _y += 17;
        write(8, _y, string_copy(notes[_i][0], 1, 56), #ff6b6b);
    }
    matrix_set(matrix_world, _before);
    surface_reset_target();
};
