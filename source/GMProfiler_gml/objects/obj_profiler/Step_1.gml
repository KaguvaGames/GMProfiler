/// @desc A frame ends here, and the next one starts
next_zone("");
profiler_frame();
frames++;
next_zone("Step events");
if (!profiler_is_active()) exit;
if (plots)
{
    profiler_plot("fps", fps);
    profiler_plot("instances", instance_count);
    if (current_time >= next_plot)
    {
        next_plot = current_time + 500;
        profiler_plot("memory", profiler_get_memory());
    }
}
if (current_time >= next_look)
{
    next_look = current_time + 500;
    look();
}
