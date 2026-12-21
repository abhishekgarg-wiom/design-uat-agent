#!/bin/bash
# frames.sh <ticket> <prefix> <n> : rapid screencaps to check motion (no ffmpeg needed)
. "$(dirname "$0")/env.sh"
mkdir -p "$UAT_RUNS/$1/motion"; for i in $(seq -w 1 ${3:-12}); do adb exec-out screencap -p > "$UAT_RUNS/$1/motion/$2_$i.png"; done; ls "$UAT_RUNS/$1/motion" | grep "^$2_" | wc -l
