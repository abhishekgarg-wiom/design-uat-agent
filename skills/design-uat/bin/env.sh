# source me: loads ~/.design-uat/config.env
UAT_HOME="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd -P)"
UAT_PY="$(cd "$UAT_HOME/../.." && pwd)/.venv/bin/python"
CFG="${UAT_CONFIG:-$HOME/.design-uat/config.env}"
[ -f "$CFG" ] || { echo "missing $CFG (copy config.example.env)"; return 1 2>/dev/null || exit 1; }
set -a; . "$CFG"; set +a
export UAT_HOME UAT_PY ANDROID_SERIAL="$UAT_SERIAL"
mkdir -p "$UAT_RUNS"
mask(){ sed -E 's/[0-9]{10}/<num>/g'; }
