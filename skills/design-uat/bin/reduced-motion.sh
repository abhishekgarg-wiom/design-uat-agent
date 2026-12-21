#!/bin/bash
# reduced-motion.sh on|off  (on = animator scale 0; off = delete the setting, restoring default)
. "$(dirname "$0")/env.sh"
if [ "$1" = on ]; then adb shell settings put global animator_duration_scale 0; else adb shell settings delete global animator_duration_scale >/dev/null; fi
adb shell settings get global animator_duration_scale
