#!/bin/bash
# partner-login.sh : clears the partner (CSP) app and selects the Bunny design env on its env gate.
# Then continue with ui.sh / tap.sh (login screens differ by build).
. "$(dirname "$0")/env.sh"; T="$UAT_HOME/bin/tap.sh"; U="$UAT_HOME/bin/ui.sh"; P="$UAT_PARTNER_PKG"
adb shell pm clear "$P" >/dev/null
adb shell pm grant "$P" android.permission.POST_NOTIFICATIONS 2>/dev/null
adb shell appops set "$P" SYSTEM_ALERT_WINDOW allow 2>/dev/null
adb shell monkey -p "$P" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 6
bash $T 'Bunny id' || exit 1; sleep 1; adb shell input text "$UAT_BUNNY_ID"; sleep 3
# Don't press Back (it can close the app with a floating keyboard). Hide the keyboard instead, then re-find the button.
adb shell input keyevent 111; sleep 2
bash $T 'Use this environment' || { adb shell input swipe 540 1800 540 900 300; sleep 1; bash $T 'Use this environment'; }
sleep 6
# Dismiss common first-run screens if present.
for b in 'Allow' 'अनुमति दें' 'While using the app' 'Skip' 'छोड़ें' 'समझ गया' 'OK'; do bash "$U" 2>/dev/null | grep -qF "'$b'" && bash $T "$b" && sleep 2; done
bash "$U"
