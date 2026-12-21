#!/bin/bash
# shot.sh <ticket> <name>  -> $UAT_RUNS/<ticket>/<name>.png
. "$(dirname "$0")/env.sh"
mkdir -p "$UAT_RUNS/$1"; adb exec-out screencap -p > "$UAT_RUNS/$1/$2.png" && echo "$UAT_RUNS/$1/$2.png"
