#!/usr/bin/env bash
# driver-smoke.sh against a real vpilot: a throwaway daemon (its own socket and
# state, no graph listener, no mesh) running e2e/stand-in-claude, one session
# asked to touch a file, so it waits on a Bash permission prompt.
#
#   e2e/vpilot-smoke.sh [VATLAS] [VPILOT]
#
# Never the operator's vpilot: everything lives in a fresh temporary directory.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
vatlas=${1:-${CARGO_TARGET_DIR:-target}/debug/vatlas}
vpilot=${2:-vpilot}
dir=$(mktemp -d "${TMPDIR:-/tmp}/vatlas-smoke.XXXXXX")
mkdir -p "$dir/run" "$dir/state" "$dir/work"
chmod 700 "$dir/run"
sock=$dir/run/api.sock
"$vpilot" daemon --socket "$sock" --hook-socket "$dir/run/hook.sock" --claude "$here/stand-in-claude" \
  --state-dir "$dir/state" --runtime-dir "$dir/run" --graph off --graph-listen off --mesh-listen off \
  --host smoke >"$dir/daemon.log" 2>&1 &
daemon=$!
trap 'kill "$daemon" 2>/dev/null || true; wait "$daemon" 2>/dev/null || true; rm -rf "$dir"' EXIT
for _ in $(seq 1 50); do [ -S "$sock" ] && break; sleep 0.1; done
id=$("$vpilot" --socket "$sock" start "$dir/work" --backend host | sed 's/.*"id":"\([^"]*\)".*/\1/')
for _ in $(seq 1 100); do "$vpilot" --socket "$sock" ls | grep -q "$id.*idle" && break; sleep 0.1; done
"$vpilot" --socket "$sock" send "$id" "touch probe.txt" >/dev/null
for _ in $(seq 1 100); do "$vpilot" --socket "$sock" ls | grep -q "$id.*awaiting-permission" && break; sleep 0.1; done
XDG_RUNTIME_DIR=$dir/run "$here/driver-smoke.sh" "$vatlas" -- --vpilot "$sock"
if "$vpilot" --socket "$sock" ls | grep -q "$id"; then
  echo "smoke: vpilot still lists $id after Stop" >&2
  exit 1
fi
echo "smoke: vpilot ended $id"
