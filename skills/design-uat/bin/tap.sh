#!/bin/bash
# tap.sh 'exact visible text'  -> taps its centre
. "$(dirname "$0")/env.sh"
L=$(bash "$UAT_HOME/bin/ui.sh" | grep -F "'$1'" | head -1)
[ -z "$L" ] && { echo "MISSING: $1"; exit 1; }
XY=${L##*@ }; adb shell input tap ${XY%,*} ${XY#*,}
