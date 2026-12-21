/// @desc The last event of the frame: the overlay comes on top
next_zone("");
if (shown && surface_exists(panel) && surface_exists(graph))
{
    var _zone = profiler_begin("GMProfiler overlay"), _align = draw_get_halign(), _valign = draw_get_valign(), _font = draw_get_font(), _alpha = draw_get_alpha();
    var _shader = shader_current(), _s = surface_get_width(panel) / panel_w, _x = options.left, _y = options.top;
    if (_shader != -1) shader_reset();
    gpu_push_state();
    gpu_set_blendmode(bm_normal);
    gpu_set_blendenable(true);
    gpu_set_cullmode(cull_noculling);
    gpu_set_ztestenable(false);
    draw_set_alpha(1);
    draw_set_valign(fa_top);
    draw_set_font(options.font);
    gpu_set_blendenable(options.alpha < 1);
    draw_surface_ext(panel, _x, _y, 1, 1, 0, c_white, options.alpha);
    gpu_set_blendenable(false);
    // the ring: first the older part
    draw_surface_part_ext(graph, column, 0, graph_w - column, graph_h, _x + 8 * _s, _y + 26 * _s, 2 * _s, _s, c_white, 1);
    if (column > 0) draw_surface_part_ext(graph, 0, 0, column, graph_h, _x + (8 + (graph_w - column) * 2) * _s, _y + 26 * _s, 2 * _s, _s, c_white, 1);
    gpu_set_blendenable(true);
    box(_x + 8 * _s, _y + (26 + graph_h / 2) * _s, graph_w * 2 * _s, max(1, _s), #8b9ab5);
    write(_x + 8 * _s, _y + 5 * _s, $"{string_format(profiler_get_frame_ms(), 1, 1)} ms a frame", #e8eef8, fa_left, 0.5 * _s);
    write(_x + 230 * _s, _y + 5 * _s, $"{string_format(profiler_get_busy_ms(), 1, 1)} ms of work", #e8eef8, fa_center, 0.5 * _s);
    write(_x + 452 * _s, _y + 5 * _s, $"{fps} fps", #e8eef8, fa_right, 0.5 * _s);
    gpu_pop_state();
    draw_set_halign(_align);
    draw_set_valign(_valign);
    draw_set_font(_font);
    draw_set_alpha(_alpha);
    if (_shader != -1) shader_set(_shader);
    profiler_end_at(_zone);
}
next_zone("Between frames");
