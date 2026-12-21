#!/bin/bash
# Tests the C++ part alone (Linux or Mac): bash tests/run.sh [cost | live <port> <seconds> [network]]     SAN=1: with sanitizers
cd "$(dirname "$0")/.."
S=source/GMProfiler_gml/extensions/GMProfiler/source; OUT="${OUT:-/tmp/gmprofiler_core}"; mkdir -p "$OUT"
F="-O2"; [ -n "$SAN" ] && F="-O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer" && OUT="$OUT/san" && mkdir -p "$OUT"
CXX="${CXX:-c++}"; I="-std=c++17 -I$S/src/core -isystem $S/third_party/tracy/public -isystem $S/third_party"
$CXX $I $F -w -c $S/src/core/tracy_link.cpp -o "$OUT/link.o" || exit 1
$CXX $I $F -Wall -Wextra -Wconversion -Wshadow -Werror -c $S/src/core/profiler.cpp -o "$OUT/profiler.o" || exit 1
$CXX $I $F -Wall -Wextra -c $S/src/core/memory.cpp -o "$OUT/memory.o" || exit 1
$CXX $I $F tests/core_test.cpp "$OUT"/*.o -o "$OUT/core_test" -lpthread $([ "$(uname)" = Linux ] && echo -ldl) || exit 1
cd "$OUT" && ./core_test "$@"
