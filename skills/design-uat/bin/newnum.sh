#!/bin/bash
# newnum.sh <name> : creates $UAT_PHONES_DIR/<name>.txt with a fresh random test number (prefix from config). Prints the path only.
. "$(dirname "$0")/env.sh"; mkdir -p "$UAT_PHONES_DIR"; chmod 700 "$UAT_PHONES_DIR"
F="$UAT_PHONES_DIR/$1.txt"; [ -e "$F" ] && { echo "exists: $F"; exit 1; }
N=$UAT_TEST_PREFIX; while [ ${#N} -lt 10 ]; do N="$N$((RANDOM%10))"; done; printf %s "$N" > "$F"; chmod 600 "$F"; echo "$F"
