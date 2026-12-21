#!/bin/bash
. "$(dirname "$0")/env.sh"; adb shell settings put system font_scale "${1:-1.0}"; adb shell settings get system font_scale
