# GMProfiler

See where the time of a GameMaker game goes, frame by frame, with the [Tracy profiler](https://github.com/wolfpld/tracy) or right inside the game. Every function starts with `profiler_`.

- **Zones:** name a stretch of code and see how long it takes, in every single frame.
- **Without any code:** `profiler_auto()` marks the frames, splits them into steps, drawing, GUI and waiting, and plots fps, instances and memory.
- **Tracy, live:** connect its viewer to the running game, on the same computer, over a cable to a phone, or over your network.
- **Overlay in the game:** frame graph, slowest zones and the slowest frame. Works everywhere, also in browsers.
- **Recordings:** keep the last seconds and save them after a stutter, with no other program.
- **Closed by default:** finished games open no port, and only your own computer can connect.

```gml
// Once, at the start
profiler_auto();
profiler_overlay();
profiler_start();       // Tracy's viewer can connect now

// Where you want to look closer
profiler_begin("Enemies");
// ...
profiler_end();
```

![The overlay beside a small game](docs/pictures/overlay.png)

![The same game in Tracy](docs/pictures/tracy.png)

One slow frame between normal ones, from a recording that the game saved by itself (Tracy gives recordings no colours):

![A slow frame in Tracy](docs/pictures/tracy_frame.png)

[The guide](docs/GUIDE.md) explains every function. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## When to use it

**A good choice for:**

- Finding out why one frame was slow, part by part, and not only the average.
- Finished games, which GameMaker's Debugger can't look into, and browsers, where show_debug_overlay doesn't work.
- Saving the last seconds after a stutter and looking at them later in the free Tracy viewer.

**Better with something else:**

- Starting out and not knowing where the time goes: the Profiler in GameMaker's Debugger lists every function by itself.
- Counting texture swaps and vertex batches: show_debug_overlay shows them, and this extension can't.
- Hundreds of measured parts a frame on an iPhone: each one costs about 0.01 ms there, so mark only a few.

## Which tool for what?

| | GameMaker's Debugger (Profiler tab) | `show_debug_overlay` | GMProfiler |
|---|---|---|---|
| Needs | Debug mode, from GameMaker | one line of code | one line of code |
| Shows | time and calls of each function, added up or per step | fps, time of steps, drawing, garbage collector, texture swaps and vertex batches | your zones, function by function, in each frame |
| One single slow frame | no: totals and averages | a bar in a graph | yes, zone by zone |
| Your own zones, plots, messages, pictures | no (custom graphs with `debug_event` only in Debug mode) | your own panels (`dbg_view`), no times | yes |
| Finished games | no | yes, not in browsers | yes |
| Record and look later | no | no | yes |
| Every function without any code | **yes** | no | no: events with a tool, functions by hand |
| Texture swaps, vertex batches | no | **yes** | no: GML can't read them |

Use GameMaker's own profiler first when you don't know where to begin: it lists every function by itself. Use this one to find out why *that* frame was slow.

## What a zone costs

Measured with the demo's own page, one `profiler_begin` with its `profiler_end`, best of 10 rounds of 5,000, in nanoseconds. 1,000 ns are 0.001 ms.

| | Windows PC | Mac (Apple M1) | Linux (virtual machine) | iOS simulator | Edge, no window |
|---|---:|---:|---:|---:|---:|
| `PROFILE_BEGIN` and `PROFILE_END`, `PROFILER_ON` is `false` | 0 | 0 | 0 | 0 | 0 |
| Nobody looks | 360 | 165 | 1,040 | 8,100 | 60 |
| Port open, no viewer | 370 | 165 | 1,170 | 7,700 | 40 |
| Overlay or statistics | 450 | 195 | 1,280 | 8,100 | 1,800 |
| Recording | 540 | 230 | 1,730 | 7,800 | 4,700 |
| `profiler_zone` with a function | 1,400 | 640 | 4,370 | 8,400 | 180 |
| `profiler_plot` (one call) | 320 | 150 | 960 | 3,600 | 40 |

The machines did other work too, so take these as sizes, not as exact numbers: two runs differ by a tenth, sometimes more. All are for GameMaker's virtual machine (VM). In the iOS simulator native code (YYC) gave the same.

- `PROFILER_ON false`: the compiler leaves the macros out. That is what a release build should use.
- Most of the time is GameMaker calling a function of an extension. The C++ behind it needs 5 ns on the Mac when nobody looks, 200 ns with statistics and a recording.
- **On iOS every call of an extension is slow**, whatever the function does: about 4 µs in the simulator, and on a real iPhone 13 a zone took 9,600 ns (`profiler_plot` 4,800). Use few zones there: 100 of them take about 1 ms.
- On a computer, 1,000 zones in a frame are fine while you look for something. Don't put a zone around every bullet.

## Does it work?

| Platform | Self-test | Tracy |
|---|---|---|
| Windows 10, VM | 162 of 162 | yes |
| macOS (Apple M1), VM | 162 of 162 | yes |
| Linux (Ubuntu, virtual machine), VM | 162 of 162 | yes |
| Android 15 emulator (arm64), VM | 162 of 162 | yes, through `adb` |
| iOS 27 simulator, VM | 162 of 162 | yes |
| iOS 27 simulator, YYC | 162 of 162 | yes |
| iPhone 13 (real phone), VM | 162 of 162 | not tried |
| Pixel 9 (real phone, Android 17), VM | 162 of 162 | not tried |
| HTML5 in Edge, without a window | 141 of 141 | not possible in browsers |

The C++ alone has 370 checks more on macOS and Linux, on Linux also with address and undefined behaviour sanitizers. The browser version has 319 in Node. The demo was also built with every event in a zone (`tools/profiler_events.py`), and with `PROFILER_ON` `false`: then no port opens.

"Tracy" means: while the game ran, Tracy's own `tracy-capture` connected to it and got every expected zone, plot and message. On the real phones only the self-test ran, with no computer connected.

### Never tried

- Tracy connected to a real phone: on the iPhone 13 and the Pixel 9 only the self-test ran. Tablets: none.
- A connection over the network (`profiler_start(true)`): only the connection on the same device, and through `adb` to the emulator.
- Firefox and Safari: only Edge without a window.
- Android on 32-bit ARM (armeabi-v7a) and x86_64: the libraries are built, nobody ran them.
- Native code (YYC) on Windows, macOS, Linux and Android.
- The IDE itself: the demo was built with GameMaker's command line.

GX.games and consoles are not supported.

## Names and other tools

Searched on 20 December 2026: YoYo Games publishes no extension like this, and none for Tracy. We found no other GameMaker extension with this name and none that connects GameMaker to Tracy. GameMaker has no functions that start with `profiler_`.

Other tools for GameMaker: [microtester](https://github.com/GameMakerDiscord/microtester) compares how fast two pieces of code are; some debug menus have a graph of the frame rate.

## Support

GMProfiler is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free for everything, also in games that you sell, when your credits say:

> Uses GMProfiler by Kaguva Games

See [LICENSE](LICENSE). The native libraries contain Tracy's client (BSD 3-clause) with LZ4, concurrentqueue, SPSCQueue and rpmalloc: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) has their licences, and goes with every game that contains them. A build with `PROFILER_ON false` still contains the library; remove the extension from the project if you want it out.

This is not a product of YoYo Games or of Tracy's author.
