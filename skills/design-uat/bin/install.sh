#!/bin/bash
# install.sh <apk-url|apk-file> : installs on $UAT_SERIAL. Downloads go into their own empty dir.
# Linear upload links expire after ~5 min: call list_comments again right before installing.
. "$(dirname "$0")/env.sh"
if [ -f "$1" ]; then F="$1"; else D=$(mktemp -d "$UAT_RUNS/apk.XXXX"); F="$D/app.apk"; curl -fsSL -o "$F" "$1" || { echo "download failed (expired Linear link? refetch it)"; exit 1; }; fi
adb install -r -d "$F" | tail -1
