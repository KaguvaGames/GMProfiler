# GMProfiler: the guide

- [Start in five minutes](#start-in-five-minutes)
- [Zones](#zones)
- [Frames, plots, messages](#frames-plots-messages)
- [Tracy](#tracy): this computer, phones, other computers, captures
- [The overlay](#the-overlay)
- [Recordings](#recordings)
- [Browsers](#browsers)
- [Release builds and privacy](#release-builds-and-privacy)
- [Every event in its own zone](#every-event-in-its-own-zone)
- [Statistics in code](#statistics-in-code)
- [Errors and mistakes](#errors-and-mistakes)
- [Limits](#limits)

## Start in five minutes

Import the extension `GMProfiler` (with `ExtensionCore`), the scripts `GMProfiler_API`, `GMProfiler_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`, and `obj_profiler`, `spr_profiler` and `fnt_profiler`. Then, once, when the game starts:

```gml
profiler_auto();       // frames, events and plots, without any other code
profiler_overlay();    // the picture in the corner of the game
profiler_start();      // lets Tracy's viewer on this computer connect
```

Put your own zones where you want to look closer:

```gml
profiler_begin("Enemies");
// ... the code
profiler_end();
```

Call `profiler_auto` early, in the first object of the first room: its events then run before those of the objects made later.

## Zones

A zone is a stretch of code with a name. Zones can be inside zones.

| | |
|---|---|
| `profiler_begin(name)` | starts a zone and returns its handle |
| `profiler_end()` | ends the zone that was started last. `false` when none is open |
| `profiler_end_at(handle)` | ends this zone and all that are still open inside it. For code with several ways out |
| `profiler_begin_at(function, file, line)` | a zone with its place in the code. `PROFILE_FUNCTION` calls it for you |
| `profiler_text(text)` | adds a text to the open zone: the name of a level, a state |
| `profiler_value(number)` | adds a number to it: how many enemies |
| `profiler_colour(colour)` | another colour, only for this time and only in Tracy |
| `profiler_define(name, [colour], [group], [idle])` | colour and group of all zones with this name. `idle`: the zone only waits, so its time is no work |
| `profiler_zone(name, function, [colour])` | runs a function in a zone and returns its result |

**Give a zone one name.** `profiler_begin("Enemy " + string(id))` makes thousands of different zones and helps nobody. Use one name, and put what changes into `profiler_value` or `profiler_text`.

**The safe way.** `profiler_zone` ends its zone in every case, also when the function returns early or throws an error:

```gml
var _path = profiler_zone("Path", function() { return find_path(x, y); });
```

It costs about four times as much as `profiler_begin` and `profiler_end`, so use it around larger things.

**A zone that is left open** is closed when the frame ends. GMProfiler writes its name to the output window and shows it in the overlay.

### Zones that disappear

Three macros do the same as the functions, and nothing at all while `PROFILER_ON` is `false`. Not even their arguments are looked at.

```gml
function find_path(_x, _y)
{
    PROFILE_FUNCTION;                    // zone "find_path", with file and line
    PROFILE_BEGIN("Neighbours");
    // ...
    PROFILE_END();
    PROFILE_END();
}
```

`PROFILER_ON` is at the top of the script `GMProfiler_Tools`. To switch everything off in one configuration, add a line there:

```gml
#macro Release:PROFILER_ON false
```

`PROFILE_FUNCTION` names methods too: a method `find` of the constructor `Swarm` becomes `find (Swarm)`. The full name that GameMaker gives is in Tracy, as the zone's function.

## Frames, plots, messages

| | |
|---|---|
| `profiler_auto([enable], [plots])` | the easy way: marks every frame, puts the events into the zones below, and plots `fps`, `instances` and `memory` |
| `profiler_frame()` | a frame ends here. Only when you use none of `profiler_auto`, `profiler_overlay` and `profiler_screenshots`: they call it |
| `profiler_frame_named(name)` | something else that repeats: a step of the physics, a packet of the network |
| `profiler_plot(name, value)` | a point of a graph over time |
| `profiler_plot_style(name, [type], [steps], [filled], [colour])` | `ProfilerPlot.Number`, `Memory` (bytes) or `Percent` |
| `profiler_message(text, [colour], [severity])` | a line in Tracy's list of messages, at this moment. `ProfilerSeverity.Trace` to `Fatal` |
| `profiler_info(text)` | a fact about the game that is in every capture, such as its version |
| `profiler_screenshots([every])` | a small picture of the game once in so many frames, shown above Tracy's timeline. 0 = none. Costs time: the game waits for the graphics card |
| `profiler_frame_image(surface, [width])` | the same for one surface, by hand |

The zones that `profiler_auto` makes:

| Zone | What is in it |
|---|---|
| Step events | Begin Step, alarms, input, Step, collisions, End Step |
| Draw events | all of Draw |
| GUI events | the application surface on the screen, and Draw GUI |
| Between frames | GameMaker's own work, asynchronous events, and waiting for the screen. It is marked as waiting |

They come from the events of `obj_profiler`, so a few events of other objects can fall just before or after a border: Begin Step events of objects that are older than it, for example. If you use `instance_deactivate_all`, activate `obj_profiler` again right after it.

**Draw calls** are not in the list, because no GML function tells their number. GameMaker's own debug overlay shows them (`show_debug_overlay`).

## Tracy

[Tracy](https://github.com/wolfpld/tracy) is a free profiler with a viewer for Windows, Mac and Linux. **The viewer must have the same version as the extension**: 0.15.1, also in `profiler_get_tracy_version()`. The viewer, `tracy-capture` and the other programs are on [Tracy's release page](https://github.com/wolfpld/tracy/releases/tag/v0.15.1).

| | |
|---|---|
| `profiler_start([network], [port], [in_release])` | opens the port. Returns a `ProfilerError` |
| `profiler_stop()` | closes it. The end of the game does it too |
| `profiler_is_running()` | the port is open |
| `profiler_is_connected()` | a viewer is there |
| `profiler_get_port()` | 8086, or the next free one up to 8105 |

Starting takes about a fifth of a second, because Tracy measures the clock of the processor. Do it at the start of the game.

Nothing is collected before a viewer connects. From then on Tracy keeps in memory what it could not send yet, so a very slow connection makes the game grow.

**This computer:** start the game, start the viewer, press Connect.

**An Android phone on a cable:** no network needed, and the port stays closed for everybody else.

```
adb forward tcp:8086 tcp:8086
```

Then connect the viewer to `127.0.0.1`, after the game has opened its port: adb answers earlier, and the viewer then says that the client has disconnected. The game needs the Internet permission (Game Options, Android, Permissions), or Android lets it open no port.

**A phone, tablet or another computer in your network:** `profiler_start(true)`. The viewer lists games it finds, or you type the address of the device. iPhones don't announce themselves: type the address.

**A Mac app with the sandbox** needs "Allow incoming network connections" in Game Options.

**Without the viewer's window:** `tracy-capture` writes a file that the viewer opens later.

```
tracy-capture -a 127.0.0.1 -o game.tracy -s 10
```

## The overlay

![The overlay](pictures/overlay.png)

| | |
|---|---|
| `profiler_overlay([show], [options])` | shows or hides it. Options: `left`, `top` (GUI units), `scale` (0 = by the height of the GUI), `zones` (how many), `alpha`, `font` |
| `profiler_overlay_visible()` | |

From top to bottom:

- **Frame graph:** one column for each frame. Coloured is work, grey is waiting. The line is the time that a frame may take at the game's speed. Red columns had more work than that.
- **Zones** of the last half second, per frame: `own ms` without the zones inside, `all ms` with them, `worst` in one frame, `calls` in each frame.
- **The slowest frame** of the last seconds, zone by zone.
- What Tracy and the recording do, and mistakes such as zones left open.

The overlay has a zone too, so you see what it costs itself.

## Recordings

A recording needs no viewer and works on every platform, also for a player who says "it stutters".

```gml
profiler_record_start(10);              // keeps the last 10 seconds, over and over
// ... later, just after something went wrong:
profiler_record_save("stutter.json");   // in the game's save folder. In browsers: a download
```

| | |
|---|---|
| `profiler_record_start([seconds])` | up to 3600. Forgets an older recording |
| `profiler_record_stop()` | stops, and keeps what there is |
| `profiler_record_save([file])` | returns a `ProfilerError`. Long recordings take a moment to write |
| `profiler_record_get_buffer()` | the same text in a new buffer, to send it somewhere. `undefined` when there is none |
| `profiler_record_clear()` | forgets it |
| `profiler_is_recording()`, `profiler_record_length()` | state, and seconds that it holds |

The file is in Chrome's trace format. Open it with [Perfetto](https://ui.perfetto.dev) or `chrome://tracing`, or turn it into a capture for Tracy:

```
tracy-import-chrome stutter.json stutter.tracy
```

Zones, texts, plots, messages and frame marks are in it. Colours and pictures are not.

## Browsers

A page can't open a port, so Tracy can't connect to it. Everything else works: zones, overlay, statistics and recordings. `profiler_start` gives the zones to the browser's own tools instead: open them with F12, go to Performance, record. In Chrome and Edge the zones are in a group of tracks called GMProfiler; other browsers show them among the page's timings (User Timing).

- Browsers make their clock coarse on purpose: steps of 0.1 ms in Chrome and Edge, up to 1 ms in others. Short zones show as 0; their average over many frames is still right.
- Only Chrome and Edge tell the memory (`profiler_get_memory`). Others give 0.
- `PROFILE_FUNCTION` can't tell the name of a method there: it shows `anon (Swarm)`. Functions of scripts have their name. Use `PROFILE_BEGIN("find")` in methods.
- Statistics and recordings cost more than in other games, some microseconds a zone.
- `profiler_is_connected` is always `false`, `profiler_get_port` 0, and pictures are not sent.

## Release builds and privacy

`profiler_start` opens a port on the player's device. So:

- **A finished game opens none.** In a game that was not started from GameMaker, `profiler_start()` returns `ProfilerError.ReleaseBuild` and does nothing, unless the third argument is `true`.
- **Only this computer can connect.** The port is bound to 127.0.0.1. With `network` = `true` every device in the network can connect and read zone names, texts, messages and pictures. **There is no password**, because Tracy has none. Use it at home or in your office, never in a build for players.
- Tracy's captures usually contain the name of the user and of the computer. GMProfiler leaves both out, because captures are given to others. The operating system, the processor and the amount of memory are in it.
- The texts you add yourself are in every capture and recording: no names or passwords of players.

The overlay and recordings open no port and also work in release builds.

## Every event in its own zone

GameMaker can't tell an extension when an event of an object starts. `tools/profiler_events.py` writes a **copy** of your project in which every event of every object is a zone, such as `obj_enemy: Step`:

```
python tools/profiler_events.py C:\Games\MyGame C:\Temp\MyGame_profiled
```

Open the copy in GameMaker, or build it with Igor. Your project is only read. Events that end early with `exit` or `return` end their zone too, and line numbers in error messages stay the same. Events the tool is not sure about stay as they were, and it lists them. `--skip obj_a,obj_b` leaves objects out.

An event with a zone costs a little more. With thousands of instances, that shows in the numbers: see [what a zone costs](../README.md#what-a-zone-costs).

## Statistics in code

| | |
|---|---|
| `profiler_stats_enable(enable)` | collects without showing the overlay. The overlay switches it on by itself |
| `profiler_stats_enabled()` | |
| `profiler_get_zones([most])` | array of structs: `name`, `group`, `colour`, `idle`, `ms`, `self_ms`, `max_ms`, `calls`, per frame over the last half second. The most own time first |
| `profiler_get_zone_ms(name)` | this zone in the last frame, all calls together |
| `profiler_get_frame_ms()`, `profiler_get_busy_ms()` | the last frame from start to start, and without waiting |
| `profiler_get_frame([slowest])` | struct `ms`, `busy_ms`, `spans`: each with `name`, `colour`, `idle`, `level`, `at`, `ms` |
| `profiler_report([most])` | the zones as a table in a text, for the output window |
| `profiler_get_memory()` | bytes that the program uses, as the system counts them |
| `profiler_is_active()` | somebody looks: viewer, overlay or recording |
| `profiler_get_depth()` | zones open now |
| `profiler_get_version()`, `profiler_get_tracy_version()` | |

A test that fails when the game gets slower:

```gml
if (profiler_get_zone_ms("Enemies") > 4) show_debug_message("Enemies: too slow");
```

## Errors and mistakes

`ProfilerError`, in words with `profiler_error_text(error)`:

| | |
|---|---|
| `Ok` | 0 |
| `ReleaseBuild` | a finished game opens no port without being told to; or `PROFILER_ON` is `false` |
| `NoPort` | the port is taken, or the system allows none (Android without the Internet permission) |
| `InvalidArgument` | |
| `NothingRecorded` | |
| `FileError` | the file could not be written |
| `NotOnThisPlatform` | a very old browser |

`profiler_get_problems()` returns mistakes since the last call: zones not closed, `profiler_end` without a beginning, zones too deep, too many names. With `profiler_auto` or the overlay, `obj_profiler` reads them and writes them to the output window.

## Limits

- 256 zones inside each other; 20,000 different names; texts of 16,000 bytes; names of 1,000.
- A recording holds up to 2 million events.
- On iOS every call of an extension takes some microseconds, so use few zones there: see [what a zone costs](../README.md#what-a-zone-costs).
- Call it from GameMaker's code only, as always in GML. There are no functions for other threads.
- Not on GX.games and consoles: there are no libraries for them.
