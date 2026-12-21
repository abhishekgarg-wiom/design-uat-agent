#!/bin/bash
# Installs the design-uat (v1) and design-hopper (v2) agents and skills into Claude Code (symlinks), and a Python venv for the DB helper.
set -e; D="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.claude/agents" "$HOME/.claude/skills" "$HOME/.design-uat"
ln -sfn "$D/agents/design-uat.md" "$HOME/.claude/agents/design-uat.md"
ln -sfn "$D/skills/design-uat" "$HOME/.claude/skills/design-uat"
ln -sfn "$D/agents/design-hopper.md" "$HOME/.claude/agents/design-hopper.md"
ln -sfn "$D/skills/design-hopper" "$HOME/.claude/skills/design-hopper"
[ -f "$HOME/.design-uat/config.env" ] || { cp "$D/config.example.env" "$HOME/.design-uat/config.env"; chmod 600 "$HOME/.design-uat/config.env"; echo "fill in ~/.design-uat/config.env"; }
[ -d "$D/.venv" ] || python3 -m venv "$D/.venv"; "$D/.venv/bin/pip" -q install pg8000 pillow
echo "installed. Store the DB password: security add-generic-password -s <UAT_DB_KEYCHAIN_SERVICE> -a <UAT_DB_USER> -w"
