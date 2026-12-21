#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMProfiler.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMProfiler/source/GMProfiler_gml/extensions/GMProfiler
ssh macmini "cd ~/Github && tar cf - GMProfiler/docs GMProfiler/source/GMProfiler_gml/scripts/GMProfiler_API GMProfiler/source/GMProfiler_gml/scripts/ExtensionCore_api \
  $E/GMProfiler.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json \
  \$(ls -d $E/libGMProfiler.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
