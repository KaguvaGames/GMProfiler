// Tracy's client, compiled as part of this file with the options below. No file of Tracy is changed.
//
// - ON_DEMAND: nothing is collected while no viewer is connected.
// - MANUAL_LIFETIME + DELAYED_INIT: no thread, no memory and no open port before link_start.
// - The game's own crash handling stays as it is, no machine code is sent, and nothing about other programs is recorded.
// - The names of the user and of the computer, which Tracy puts in every capture, are left out: captures are given to others.
#include "gmprofiler_names.h"
#include "tracy_link.h"

#define TRACY_ENABLE
#define TRACY_ON_DEMAND
#define TRACY_MANUAL_LIFETIME
#define TRACY_DELAYED_INIT
#define TRACY_NO_CALLSTACK
#define TRACY_NO_CRASH_HANDLER
#define TRACY_NO_SYSTEM_TRACING
#define TRACY_NO_CONTEXT_SWITCH
#define TRACY_NO_SAMPLING
#define TRACY_NO_VSYNC_CAPTURE
#define TRACY_NO_CODE_TRANSFER
#define TRACY_NO_VERIFY         // zones are closed in the right order by profiler.cpp
#define TRACY_TIMER_FALLBACK    // on processors without a steady clock Tracy would stop the game
#define TRACY_HAS_CUSTOM_GETENV // its settings come from link_start, never from the player's environment
#define TRACY_HAS_CUSTOM_USER_INFO
#define TRACY_CLIENT_ADDRESS gmprofiler_link_address()

namespace
{
bool gNetwork = false;
char gPort[16] = "";
const char* gmprofiler_link_address() { return gNetwork ? "255.255.255.255" : "127.255.255.255"; }
} // namespace

namespace tracy
{
static const char* PlatformGetEnvVar(const char* name)
{
    auto same = [name](const char* other) {
        const char* a = name;
        while (*a && *a == *other) { ++a; ++other; }
        return *a == *other;
    };
    if (!gNetwork && (same("TRACY_ONLY_LOCALHOST") || same("TRACY_ONLY_IPV4"))) return "1"; // 127.0.0.1 and nothing else
    if (gPort[0] && same("TRACY_PORT")) return gPort;
    return nullptr;
}
static const char* PlatformGetUserLogin() { return "-"; }
static const char* PlatformGetUserFullName() { return nullptr; }
static void PlatformGetHostname(char* text, int size) { if (size > 1) { text[0] = '-'; text[1] = 0; } }
} // namespace tracy

#include "TracyClient.cpp"
#include "tracy/TracyC.h"

namespace gmprofiler
{

static ___tracy_c_zone_context context(const LinkZone& z)
{
    ___tracy_c_zone_context c;
    c.id = z.id;
    c.active = z.active;
    c.connectionId = z.connection;
    return c;
}

void link_start(bool network, int port)
{
    if (link_started()) return;
    gNetwork = network;
    gPort[0] = 0;
    if (port > 0) snprintf(gPort, sizeof(gPort), "%d", port);
    tracy::s_dataPortListening.store(false);
    ___tracy_startup_profiler();
}
void link_stop()
{
    if (link_started()) ___tracy_shutdown_profiler();
}
bool link_started() { return ___tracy_profiler_started() != 0; }
int link_listening()
{
    if (!link_started()) return -1;
    return tracy::s_dataPortListening.load(std::memory_order_acquire) ? 1 : 0;
}
int link_port() { return link_started() ? int(tracy::GetProfiler().GetPort()) : 0; }
bool link_connected() { return link_started() && tracy::GetProfiler().IsConnected(); }

LinkZone link_begin(const Place* place)
{
    static_assert(sizeof(Place) == sizeof(___tracy_source_location_data), "Tracy has changed its source location");
    const auto c = ___tracy_emit_zone_begin(reinterpret_cast<const ___tracy_source_location_data*>(place), 1);
    LinkZone z;
    z.active = c.active;
    if (c.active)
    {
        z.id = c.id;
        z.connection = c.connectionId;
    }
    return z;
}
void link_end(const LinkZone& z) { ___tracy_emit_zone_end(context(z)); }
void link_text(const LinkZone& z, const char* text, std::size_t size) { ___tracy_emit_zone_text(context(z), text, size); }
void link_value(const LinkZone& z, std::uint64_t value) { ___tracy_emit_zone_value(context(z), value); }
void link_colour(const LinkZone& z, std::uint32_t colour) { ___tracy_emit_zone_color(context(z), colour); }
void link_frame(const char* name) { ___tracy_emit_frame_mark(name); }
void link_plot(const char* name, double value) { ___tracy_emit_plot(name, value); }
void link_plot_config(const char* name, int type, bool step, bool fill, std::uint32_t colour)
{
    ___tracy_emit_plot_config(name, type, step ? 1 : 0, fill ? 1 : 0, colour);
}
void link_message(const char* text, std::size_t size, std::uint32_t colour, int severity)
{
    ___tracy_emit_logString(std::int8_t(severity), std::int32_t(colour), 0, size, text);
}
void link_info(const char* text, std::size_t size) { ___tracy_emit_message_appinfo(text, size); }
void link_image(const void* rgba, int width, int height, bool flip)
{
    ___tracy_emit_frame_image(rgba, std::uint16_t(width), std::uint16_t(height), 0, flip ? 1 : 0);
}

} // namespace gmprofiler
