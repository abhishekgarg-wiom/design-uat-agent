#!/bin/bash
# Runs one Bunny Hopper script from the installed Bunny Hopper folder (never a copy in this repo).
# Usage: bh.sh <script> [args...]     e.g. bh.sh env_booking.py check --board ... --env ...
#        bh.sh --where                prints the Bunny Hopper folder and version
# Needs UAT_BUNNY_HOPPER in ~/.design-uat/config.env: the folder holding Bunny Hopper's AGENTS.md
# (a clone of its repo, or the installed plugin folder).
. "$(dirname "$0")/../../design-uat/bin/env.sh" || exit 1
BH="${UAT_BUNNY_HOPPER:-}"
if [ -z "$BH" ] || [ ! -f "$BH/AGENTS.md" ] || [ ! -d "$BH/scripts" ]; then
  echo "BUNNY HOPPER NOT FOUND: set UAT_BUNNY_HOPPER to the folder holding its AGENTS.md and scripts/"; exit 3
fi
PY="${UAT_BH_PY:-python3}"
if [ "$1" = "--where" ]; then
  ver=$(sed -nE 's/.*"version" *: *"([^"]+)".*/\1/p' "$BH/.claude-plugin/plugin.json" 2>/dev/null | head -1)
  echo "bunny-hopper: $BH (version ${ver:-unknown})"; exit 0
fi
s="$1"; shift
case "$s" in */*|"") echo "usage: bh.sh <script.py> [args]"; exit 2;; esac
[ -f "$BH/scripts/$s" ] || { echo "no such Bunny Hopper script: $s"; exit 2; }
exec "$PY" -I -X utf8 "$BH/scripts/$s" "$@"
