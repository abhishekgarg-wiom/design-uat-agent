#!/bin/bash
# customer-login.sh <flow|none> <phone-file> [en|hi]
# Clears the app, picks the Bunny env, applies the flow deeplink, logs in. Labels are the app's English UI.
. "$(dirname "$0")/env.sh"; T="$UAT_HOME/bin/tap.sh"; P="$UAT_CUSTOMER_PKG"
adb shell pm clear "$P" >/dev/null
adb shell am start -n "$P/$UAT_CUSTOMER_ACTIVITY" >/dev/null; sleep 6
bash $T 'Bunny id'; sleep 1; adb shell input text "$UAT_BUNNY_ID"; sleep 1; adb shell input keyevent 4; sleep 1
adb shell input swipe 540 2000 540 600 400; sleep 1
bash $T 'Use this environment and restart'; sleep 4
adb shell am start -n "$P/$UAT_CUSTOMER_ACTIVITY" >/dev/null; sleep 4
[ "$1" != none ] && adb shell am start -a android.intent.action.VIEW -d "${UAT_FLOW_DEEPLINK//\{flow\}/$1}" "$P" >/dev/null
sleep 8
bash $T 'Don’t allow'; sleep 3
bash $T 'Change language'; sleep 2
bash $T 'I want a new connection'; sleep 3; adb shell input keyevent 4; sleep 2
L=$(bash "$UAT_HOME/bin/ui.sh" | grep -iE 'mobile|number' | head -1); XY=${L##*@ }; [ -n "$L" ] && adb shell input tap ${XY%,*} ${XY#*,}; sleep 1
adb shell input text "$(cat "$2")"; sleep 1
bash $T 'Verify number'; sleep 6
bash $T 'Enter OTP myself'; sleep 2; adb shell input text "$UAT_OTP"; sleep 7
if [ "$3" = hi ]; then bash $T 'Change language'; sleep 2; bash $T 'हिंदी' || true; fi
bash "$UAT_HOME/bin/ui.sh"
