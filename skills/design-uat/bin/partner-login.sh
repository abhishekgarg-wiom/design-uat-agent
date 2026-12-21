#!/bin/bash
# partner-login.sh <phone-file> : clears the partner (CSP) app and selects the Bunny env on its env gate.
# The login screens differ by build; continue with ui.sh / tap.sh from the printed screen.
. "$(dirname "$0")/env.sh"; T="$UAT_HOME/bin/tap.sh"; P="$UAT_PARTNER_PKG"
adb shell pm clear "$P" >/dev/null
adb shell monkey -p "$P" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
bash $T 'Bunny id'; sleep 1; adb shell input text "$UAT_BUNNY_ID"; sleep 1; adb shell input keyevent 4; sleep 1
bash $T 'Use this environment'; sleep 6
bash "$UAT_HOME/bin/ui.sh"
echo "phone file: $1 (type it with: adb shell input text \"\$(cat $1)\")"
