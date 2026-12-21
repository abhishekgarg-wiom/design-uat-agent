#!/bin/bash
# repo.sh <repo> [branch] : clone/fetch read-only into $UAT_REPOS, print the commit. Never commits or pushes.
. "$(dirname "$0")/env.sh"
R="$UAT_REPOS/$1"; [ -e "$R" ] && [ ! -d "$R/.git" ] && R="$UAT_REPOS/$1.git-clone"; [ -d "$R/.git" ] || gh repo clone "$UAT_GH_ORG/$1" "$R" -- -q || { echo "cannot read $1"; exit 1; }
if [ -n "$2" ]; then git -C "$R" fetch -q origin "$2" && git -C "$R" log -1 --format='%h %s' FETCH_HEAD; else git -C "$R" pull -q --ff-only; git -C "$R" log -1 --format='%h %s'; fi
