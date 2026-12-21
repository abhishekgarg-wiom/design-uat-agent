#!/bin/bash
# Prints every on-screen text / content-desc with its tap centre. Masks 10-digit numbers.
. "$(dirname "$0")/env.sh"
T=$(mktemp -d); adb shell uiautomator dump /sdcard/uat_ui.xml >/dev/null 2>&1; adb pull /sdcard/uat_ui.xml "$T/ui.xml" >/dev/null 2>&1
python3 -I - "$T/ui.xml" <<'P' | sed -E 's/[0-9]{10}/<num>/g'
import re,sys
x=open(sys.argv[1],encoding='utf-8').read()
for m in re.finditer(r'(?:text|content-desc)="([^"]+)"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',x):
    t,a,b,c,d=m.groups(); print(f"{t!r} @ {(int(a)+int(c))//2},{(int(b)+int(d))//2}")
P
