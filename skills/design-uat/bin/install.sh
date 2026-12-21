#!/bin/bash
# install.sh <apk-url> : downloads into its own empty dir, installs on $UAT_SERIAL
. "$(dirname "$0")/env.sh"
D=$(mktemp -d "$UAT_RUNS/apk.XXXX"); curl -fsSL -o "$D/app.apk" "$1" || exit 1
adb install -r -d "$D/app.apk" | tail -1
