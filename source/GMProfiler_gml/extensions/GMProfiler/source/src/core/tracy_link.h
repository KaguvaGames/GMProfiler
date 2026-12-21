// The connection to Tracy. Everything that knows Tracy is behind these functions (tracy_link.cpp).
#pragma once
#include <cstddef>
#include <cstdint>

namespace gmprofiler
{

// What Tracy wants to know about a zone's place. Must stay in memory, at the same address, for as long as the program runs
struct Place
{
    const char* name;
    const char* function;
    const char* file;
    std::uint32_t line;
    std::uint32_t colour; // 0xRRGGBB, 0 = Tracy chooses
};

struct LinkZone
{
    std::uint32_t id = 0;
    std::int32_t active = 0;
    std::uint64_t connection = 0;
};

// Opens the port. network: every device may connect, and the program announces itself in the network. Otherwise only this computer
void link_start(bool network, int port);
// Closes the port and ends Tracy's threads
void link_stop();
bool link_started();
// 0 = not decided yet, 1 = the port is open, -1 = not started
int link_listening();
int link_port();
bool link_connected();

LinkZone link_begin(const Place* place);
void link_end(const LinkZone& zone);
void link_text(const LinkZone& zone, const char* text, std::size_t size);
void link_value(const LinkZone& zone, std::uint64_t value);
void link_colour(const LinkZone& zone, std::uint32_t colour);
void link_frame(const char* name); // null = the main frame. Names must stay in memory
void link_plot(const char* name, double value);
void link_plot_config(const char* name, int type, bool step, bool fill, std::uint32_t colour);
void link_message(const char* text, std::size_t size, std::uint32_t colour, int severity);
void link_info(const char* text, std::size_t size);
void link_image(const void* rgba, int width, int height, bool flip);

} // namespace gmprofiler
