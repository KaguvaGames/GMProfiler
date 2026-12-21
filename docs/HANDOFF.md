# Notes for developers

## Where things are

E = `source/GMProfiler_gml/extensions/GMProfiler`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMProfiler_API` and most of `E/*.yy` from it |
| `S/src/core/profiler.*` | zones, statistics, recordings, problems. No GameMaker and no Tracy in it |
| `S/src/core/tracy_link.*` | Tracy's client as one unit, and the few calls we need. All of Tracy's settings are at its top |
| `S/src/core/memory.cpp` | how much memory the program uses, for each system |
| `S/src/native/GMProfiler_native.cpp` | the functions of the spec: checks of arguments, buffers |
| `S/third_party/tracy` | Tracy's `public` folder, unchanged ([VERSION.txt](../source/GMProfiler_gml/extensions/GMProfiler/source/third_party/VERSION.txt)), and `gmprofiler_names.h` |
| `tools/web/profiler.js` | the same functions for browsers, in JavaScript. `make_web.py` makes `E/GMProfiler.js` from it |
| `scripts/GMProfiler_Tools` | the functions with optional arguments, the macros, `profiler_auto`, the overlay |
| `objects/obj_profiler` | frames, automatic zones, painting of the overlay |
| `scripts/scr_pf_*`, `objects/obj_pf_app` | demo, measurements, self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `tools/profiler_events.py` | the tool that puts every event of a project's copy into a zone |

## How it works

- **When nobody looks** (no viewer, no statistics, no recording) `profiler_begin` only notes that a zone is open. That is one check and one write.
- **Names** are kept once, for as long as the game runs: Tracy wants pointers that stay valid. That is why there is a limit of 20,000.
- **Zones and viewers:** a zone that began before a viewer connected is not ended in Tracy, and one that began in an earlier connection isn't either. Tracy drops a viewer that gets an end without a beginning.
- **Tracy's settings:** on demand (collects only for a viewer), started and stopped by hand, IPv4 on 127.0.0.1 unless the game asks for the network, no call stacks, no sampling, no system tracing. Names of the user and the computer are replaced.
- **Names of symbols:** another extension could contain Tracy too, and on iOS all of them land in one program. `gmprofiler_names.h` renames everything visible. `tools/make_names.py` writes that file.
- **`profiler_auto`** hangs on the events of `obj_profiler`: Begin Step (frame, "Step events"), Pre-Draw ("Draw events"), Post-Draw ("GUI events"), GUI End ("Between frames"). GML has no other way to know when an event starts.
- **The overlay** is painted on surfaces: the table four times a second, the graph in each frame.
- **Release builds:** `GM_build_type` is `"exe"` for everything that was not started from GameMaker, also for what Igor makes with `PackageZip`. The self-test passes `true` as the third argument of `profiler_start`.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh`, then `pull_generated.sh` |
| Windows | `tools/windows/pf_build.ps1`; with Igor and the self-test: `pf_task.ps1` (`-Tracy` folder with Tracy's programs) |
| Linux | `tools/linux/pf_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/pf_run_mac.sh` (`TRACY=` folder with Tracy's programs) |
| Android | `tools/windows/pf_android.ps1`, then `pf_apk.ps1`; `tools/mac/pf_emu_capture.sh` runs the self-test with Tracy |
| iOS | `tools/mac/pf_ios_build.sh` (`KIND=YYC` for native code), then `pf_ios_sim.sh` |
| HTML5 | `tools/web/make_web.py`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `bash tests/run.sh` and `SAN=1 bash tests/run.sh` (address and undefined behaviour sanitizers): the C++ alone. `core_test cost` measures it.
- `bash tests/live.sh <folder with Tracy's programs>`: Tracy connects to that test. It also checks that the port is open on 127.0.0.1 only, that two viewers can come one after the other, and that no user name is in the capture.
- `node tests/web_test.mjs`: the browser version without a browser.
- `python tests/events_test.py`: the tool for events.
- The demo tests itself with `GMPROFILER_AUTOTEST=1`, `-autotest` or `?autotest=1`, writes `gmprofiler_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`) and a picture of each page. The number of checks is in `PF_CHECKS` (`PF_CHECKS_WEB` in browsers): a run that leaves something out is no pass. At the end it waits some seconds for Tracy, and `tests/capture.sh` checks what arrived (`CAPTURE=PASS`).

## A newer Tracy

Viewer and extension must have the same version. Replace `S/third_party/tracy` with the new `public` folder, note version and sha256 in `VERSION.txt`, run `make_names.py`, change the version in `GMProfiler_native.cpp`, README and guide, and then run all tests with Tracy's programs of that version.

## Traps that cost time

- Windows and depth: GameMaker draws nothing of an object beyond depth -16000 there, also no Draw GUI. macOS does. `obj_profiler` is at -15000.
- Browsers: fields of a struct that comes from JSON must not be called like a variable of an instance (`x`, `y`, `depth`). GameMaker's HTML5 export gives those another name in code than in the data. So the fields are `level`, `left` and `top`.
- `array_equals` is stricter in browsers: 59.5 from JSON and 59.5 in code were not equal in it.
- GML reads `[$"..."]` and `[#c9d3e4]` as access to a struct and a grid. Write a space after the bracket.
- Right after `profiler_start` a zone costs about 1 µs for half a second, because Tracy's threads start. Measure later.
- On Windows the runner writes its output file only at the end. `pf_run.ps1` therefore looks for the open port and not for a line in the log.
- extgen's C++ writes into buffers without telling GameMaker how much: `buffer_set_used_size` afterwards.
- 32-bit Android: Tracy uses `__builtin_thread_pointer`, which needs `-mtp=cp15` (`src/CMakeLists.txt`), or the library doesn't link.
- `adb forward` accepts a connection before the game has opened its port, and Tracy then says that the client has disconnected. `tests/capture.sh` tries again.
