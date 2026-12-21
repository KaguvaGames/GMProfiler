#!/bin/bash
# Waits until the demo's autotest has finished its self-test, then records the game with tracy-capture and looks at what came:
#     bash tests/capture.sh <folder with tracy-capture and tracy-csvexport> <output folder> <the game's log, or the word port> [port]
# Writes <output folder>/capture.txt and game.tracy. Works on Mac, Linux and in Git Bash.
T="$1"; O="$2"; LOG="$3"; P="${4:-8086}"
if [ "$LOG" = port ]; then # a game that writes its log only at the end (Linux): wait until the port stays open. The self-test opens it only for moments
    N=0; for i in $(seq 1000); do ss -ltn | grep -q "127.0.0.1:$P " && N=$((N + 1)) || N=0; [ $N -ge 5 ] && break; sleep 0.3; done
else for i in $(seq 900); do grep -aq "shot tests" "$LOG" 2>/dev/null && break; sleep 0.5; done; fi
rm -f "$O/game.tracy"
for try in 1 2 3 4 5 6; do # adb accepts a connection also when the game's port is not open yet: then try again
    "$T/tracy-capture" -o "$O/game.tracy" -f -a 127.0.0.1 -p "$P" -s 6 > "$O/capture_log.txt" 2>&1 & C=$!
    ( sleep 45; kill $C ) > /dev/null 2>&1 &
    wait $C; [ -s "$O/game.tracy" ] && break; sleep 0.7
done
{
    [ -s "$O/game.tracy" ] || { echo "CAPTURE=FAIL nothing came"; exit; }
    "$T/tracy-csvexport" "$O/game.tracy" > "$O/game_zones.csv" 2>/dev/null
    "$T/tracy-csvexport" -m "$O/game.tracy" > "$O/game_messages.csv" 2>/dev/null
    "$T/tracy-csvexport" -u -p "$O/game.tracy" > "$O/game_plots.csv" 2>/dev/null
    BAD=0
    for z in "Step events" "Draw events" "GUI events" "Between frames" "GMProfiler overlay" "Swarm" "Move" "Draw dots" "Slow on purpose"; do
        grep -q "^$z," "$O/game_zones.csv" || { echo "zone missing: $z"; BAD=1; }
    done
    grep -q "^find (DemoSwarmPage),scr_pf_pages," "$O/game_zones.csv" || { echo "zone missing: the function find"; BAD=1; }
    for p in fps instances memory dots; do grep -q "^$p" "$O/game_plots.csv" || { echo "plot missing: $p"; BAD=1; }; done
    grep -q "Hello from GameMaker" "$O/game_messages.csv" || { echo "message missing"; BAD=1; }
    tr '\r' '\n' < "$O/capture_log.txt" | grep -aE "^(Frames|Zones|Elapsed)" | tr '\n' ' '; echo
    cut -d, -f1-3,6,7 "$O/game_zones.csv" | head -20
    [ $BAD = 0 ] && echo "CAPTURE=PASS" || echo "CAPTURE=FAIL"
} > "$O/capture.txt" 2>&1
