#!/usr/bin/env bash
# The test driver end to end: run `vatlas --test-driver`, and through its JSON
# lines open a waiting session's card, Allow its request, and Stop it (the
# icon arms Stop, "Stop session" confirms).
#
#   e2e/driver-smoke.sh [VATLAS] [-- vatlas options]
#
# By default the scripted demo, still (`--demo evening`: a replayed graph whose
# commands append the facts vpilot would). Against a throwaway vpilot:
#   e2e/driver-smoke.sh target/debug/vatlas -- --vpilot /tmp/x/api.sock
# Needs python3 (JSON). Exits non-zero at the first step that fails.
set -euo pipefail

vatlas=${1:-${CARGO_TARGET_DIR:-target}/debug/vatlas}
shift || true
[ "${1:-}" = "--" ] && shift
args=("$@")
[ ${#args[@]} -eq 0 ] && args=(--demo evening)

coproc DRV { "$vatlas" --test-driver --size 1440x900 "${args[@]}"; }
pid=$DRV_PID
trap 'kill "$pid" 2>/dev/null || true' EXIT

# One command, its answer in $ANSWER; a refused command fails the run.
ask() {
  echo "$1" >&"${DRV[1]}"
  IFS= read -r -t 30 ANSWER <&"${DRV[0]}" || { echo "smoke: no answer to $1" >&2; exit 1; }
  case "$ANSWER" in
    '{"ok":false'*|*'"ok":false'*) echo "smoke: $1 -> $ANSWER" >&2; exit 1 ;;
  esac
}

# A query over the last dump: python3 with the nodes as `n` (a list of dicts).
q() { python3 -c "import json,sys; n=json.loads(sys.argv[1])['nodes']; print($1)" "$ANSWER"; }

# Dump until the query prints "True" (facts come back through the source), 10 s at most.
until_dump() {
  for _ in $(seq 1 100); do
    ask '{"dump":{}}'
    [ "$(q "$1")" = "True" ] && return 0
    sleep 0.1
  done
  echo "smoke: never: $1" >&2
  exit 1
}

step() { echo "smoke: $*"; }

until_dump "any('card' in x['classes'] and 'agent' in x['classes'] and 'waiting' in x['classes'] for x in n)"
session=$(q "next(x['id'] for x in n if 'card' in x['classes'] and 'agent' in x['classes'] and 'waiting' in x['classes'])")
id=${session#node:}
step "a waiting session: $id"

ask "{\"click\":{\"sel\":\"#$session\"}}"
ask "{\"click\":{\"sel\":\"#$session\"}}"
ask '{"advance":{"ms":400}}'
until_dump "any(x['id'].startswith('hot:allow:') for x in n)"
allow=$(q "next(x['id'] for x in n if x['id'].startswith('hot:allow:'))")
step "opened its card; its request: ${allow#hot:allow:}"

ask "{\"click\":{\"sel\":\"#$allow\"}}"
until_dump "not any(x['id'] == '$allow' for x in n)"
step "allowed: the request is answered"

ask "{\"click\":{\"sel\":\"#hot:stop:$id\"}}"
ask '{"dump":{}}'
[ "$(q "any(x['id'] == 'hot:stop!:$id' for x in n)")" = "True" ] || { echo "smoke: Stop did not ask first" >&2; exit 1; }
step "Stop asks first"
ask "{\"click\":{\"sel\":\"#hot:stop!:$id\"}}"
until_dump "not any(x['id'] == '$session' and 'stopped' not in x['classes'] for x in n)"
step "stopped: $id"

eval "exec ${DRV[1]}>&-"
wait "$pid"
step "ok"
