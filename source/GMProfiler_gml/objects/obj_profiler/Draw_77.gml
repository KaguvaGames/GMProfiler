/// @desc The drawing of the room is over
if (picture_every > 0 && frames mod picture_every == 0 && surface_exists(application_surface)) profiler_frame_image(application_surface);
next_zone("GUI events");
