#!/bin/bash
# Boots $UAT_AVD on $UAT_SERIAL if not already running. Touches no other device.
. "$(dirname "$0")/env.sh"
adb devices | grep -q "^$UAT_SERIAL\s*device" && { echo "running $UAT_SERIAL"; exit 0; }
PORT=${UAT_SERIAL#emulator-}
nohup "$HOME/Library/Android/sdk/emulator/emulator" -avd "$UAT_AVD" -port "$PORT" -no-snapshot-save -no-audio -dns-server 8.8.8.8,1.1.1.1 >"$UAT_RUNS/emu.log" 2>&1 &
adb -s "$UAT_SERIAL" wait-for-device; until [ "$(adb -s "$UAT_SERIAL" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 2; done
adb shell settings put system font_scale 1.0; echo "booted $UAT_SERIAL (check the app is still installed: adb shell pm list packages | grep wiom)"
