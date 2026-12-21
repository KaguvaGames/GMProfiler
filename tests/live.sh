#!/bin/bash
# A made-up game and Tracy's own programs: does everything arrive?   bash tests/live.sh <folder with tracy-capture and tracy-csvexport>
# Run tests/run.sh first: it builds the game.
T="$1"; OUT="${OUT:-/tmp/gmprofiler_core}"; cd "$OUT" || exit 1
capture() { "$T/tracy-capture" "$@" & local c=$!; ( sleep 15; kill $c 2>/dev/null ) > /dev/null 2>&1 & wait $c; }   # it waits for ever for a game that is not there
rm -f live*.tracy live*.txt; BAD=0
ok() { if eval "$1"; then echo "ok      $2"; else echo "FAILED  $2"; BAD=1; fi; }
./core_test live 0 5 > live.txt & G=$!
for i in $(seq 50); do PORT=$(sed -n 's/^port //p' live.txt); [ -n "$PORT" ] && break; sleep 0.1; done; [ -n "$PORT" ] || { echo 'no port'; exit 1; }
if command -v ss >/dev/null; then ss -ltn | grep ":$PORT " > live_port.txt; else netstat -an -p tcp | grep LISTEN | grep "[.]$PORT " > live_port.txt; fi
ok 'grep -q "127.0.0.1" live_port.txt && [ $(wc -l < live_port.txt) = 1 ]' "open for this computer only: $(tr -s ' ' < live_port.txt | head -1)"
capture -o live1.tracy -f -a 127.0.0.1 -p $PORT -s 1 > live_cap1.txt 2>&1
capture -o live2.tracy -f -a 127.0.0.1 -p $PORT -s 1 > live_cap2.txt 2>&1   # a second viewer after the first
for i in $(seq 80); do PORT2=$(sed -n 's/^again: port //p' live.txt); [ -n "$PORT2" ] && break; sleep 0.1; done
capture -o live3.tracy -f -a 127.0.0.1 -p $PORT2 -s 1 > live_cap3.txt 2>&1   # after stop and start
wait $G
for i in 1 2 3; do ok "[ -s live$i.tracy ]" "capture $i: $(grep -aE '^(Frames|Zones)' live_cap$i.txt | tr '\n' ' ')"; "$T/tracy-csvexport" live$i.tracy > live$i.csv.txt 2>/dev/null; done
"$T/tracy-csvexport" -m live1.tracy > live_msg.txt 2>/dev/null; "$T/tracy-csvexport" -u -p live1.tracy > live_all.txt 2>/dev/null
cat live1.csv.txt
for n in Enemies obj_enemy_Step_0 Wait "left open"; do ok "grep -q '^$n,' live2.csv.txt" "zone $n"; done
ok 'grep -q "obj_enemy/Step_0,7" live1.csv.txt' "file and line"
ok 'grep -q "Second round" live3.csv.txt' "zones after stop and start"
ok 'grep -q "message " live_msg.txt' "messages"
ok 'grep -q "^wave" live_all.txt && grep -q "^memory" live_all.txt' "plots"
ok '! grep -aq "User: $(id -un)" live1.tracy' "no user name"
"$T/tracy-import-chrome" core_test.json live_import.tracy > live_imp.txt 2>&1; "$T/tracy-csvexport" live_import.tracy > live_imp.csv.txt 2>/dev/null
ok 'grep -q "obj_a_Step_0" live_imp.csv.txt' "a recording opens in Tracy"
[ $BAD = 0 ] && echo LIVE=PASS || echo LIVE=FAIL; exit $BAD
