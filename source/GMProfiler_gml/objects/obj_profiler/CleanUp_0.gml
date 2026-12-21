/// @desc
if (surface_exists(panel)) surface_free(panel);
if (surface_exists(graph)) surface_free(graph);
if (zone != 0) profiler_end_at(zone);
if (stats_mine) profiler_stats_enable(false);
