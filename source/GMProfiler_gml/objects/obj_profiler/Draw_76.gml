/// @desc The steps are over. The overlay is painted here, where no other drawing is going on
next_zone("");
if (shown)
{
    var _zone = profiler_begin("GMProfiler overlay"), _align = draw_get_halign(), _valign = draw_get_valign(), _font = draw_get_font(), _alpha = draw_get_alpha();
    var _world = matrix_get(matrix_world), _shader = shader_current();
    if (_shader != -1) shader_reset();
    gpu_push_state();
    gpu_set_blendmode(bm_normal);
    gpu_set_blendenable(true);
    gpu_set_colorwriteenable(true, true, true, true);
    gpu_set_cullmode(cull_noculling);
    gpu_set_ztestenable(false);
    gpu_set_alphatestenable(false);
    gpu_set_fog(false, 0, 0, 0);
    draw_set_alpha(1);
    draw_set_valign(fa_top);
    draw_set_font(options.font);
    matrix_set(matrix_world, matrix_build_identity());
    paint_graph();
    if (current_time >= next_paint || !surface_exists(panel))
    {
        next_paint = current_time + 250;
        paint_panel(options.scale > 0 ? options.scale : clamp(display_get_gui_height() / 720, 0.5, 4));
    }
    matrix_set(matrix_world, _world);
    gpu_pop_state();
    draw_set_halign(_align);
    draw_set_valign(_valign);
    draw_set_font(_font);
    draw_set_alpha(_alpha);
    if (_shader != -1) shader_set(_shader);
    profiler_end_at(_zone);
}
next_zone("Draw events");
