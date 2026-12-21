#!/bin/bash
# Android: runs the APK that tests itself (tools/windows/pf_apk.ps1 -Autotest) in an emulator that is already open, with Tracy's own
# programs beside it, connected through adb: no network needed.
#     ADB="adb -s emulator-5554" bash tools/mac/pf_emu_capture.sh <apk> <folder with tracy-capture and tracy-csvexport> <output folder>
ADB="${ADB:-adb}"; APP=com.kaguva.gmprofiler; O="$3"; mkdir -p "$O"; rm -f "$O"/*
$ADB uninstall $APP > /dev/null 2>&1; $ADB install -r "$1" 2>&1 | tail -1
$ADB logcat -c; $ADB logcat > "$O/logcat.txt" 2>/dev/null & L=$!
$ADB forward tcp:28086 tcp:8086 > /dev/null
$ADB shell am start -W -n $APP/$APP.RunnerActivity | grep -E "Status|Error"
bash "$(dirname "$0")/../../tests/capture.sh" "$2" "$O" "$O/logcat.txt" 28086 & C=$!
N=0; until grep -q "shot tests" "$O/logcat.txt" || [ $((N++)) -gt 200 ]; do sleep 1; done; sleep 2
echo "open: $($ADB shell cat /proc/net/tcp /proc/net/tcp6 | awk 'toupper($2) ~ /:1F96$/ && $4 == "0A" {print $2}' | tr '\n' ' ')(0100007F = only this device)"
wait $C
N=0; until grep -q "RESULT=" "$O/logcat.txt" || [ $((N++)) -gt 90 ]; do sleep 1; done
$ADB exec-out screencap -p > "$O/shot.png"
$ADB shell am force-stop $APP; $ADB uninstall $APP > /dev/null; $ADB forward --remove tcp:28086; kill $L
sed -n 's/.*GPF: //p' "$O/logcat.txt"; cat "$O/capture.txt"
