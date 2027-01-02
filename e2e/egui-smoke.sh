#!/usr/bin/env bash
# The test driver end to end, a second walk: run `vatlas --test-driver`
# and, through its JSON lines and ids
# driver (spec/ids.md), read the top bar, switch the view with its control
# and with V, zoom with the bar's buttons and the wheel, pan the canvas with
# a drag, and take a snapshot.
#
#   e2e/egui-smoke.sh [VATLAS]
#
# The scripted demo, still (`--demo evening`). Needs python3 (JSON). Exits
# non-zero at the first step that fails.
set -euo pipefail

vatlas=${1:-${CARGO_TARGET_DIR:-target}/debug/vatlas}
out=$(mktemp -d)

coproc DRV { "$vatlas" --test-driver --size 1400x900 --demo evening; }
pid=$DRV_PID
trap 'kill "$pid" 2>/dev/null || true; rm -rf "$out"' EXIT

# One command, its answer in $ANSWER; a refused command fails the run.
ask() {
    echo "$1" >&"${DRV[1]}"
    IFS= read -r -t 30 ANSWER <&"${DRV[0]}" || { echo "smoke: no answer to $1" >&2; exit 1; }
    case "$ANSWER" in
        *'"ok":false'*) echo "smoke: $1 -> $ANSWER" >&2; exit 1 ;;
    esac
}

# A query over a dump: python3 with the nodes as `n`, and `by` (id -> node).
q() { python3 -c "import json,sys; n=json.loads(sys.argv[1])['nodes']; by={x['id']:x for x in n}; print($1)" "$ANSWER"; }

# Dump until the query prints "True", 10 s at most.
until_dump() {
    for _ in $(seq 1 100); do
        ask '{"dump":{}}'
        [ "$(q "$1")" = "True" ] && return 0
        sleep 0.1
    done
    echo "smoke: never: $1" >&2
    echo "$ANSWER" | head -c 2000 >&2
    exit 1
}

step() { echo "smoke: $*"; }

until_dump "all(i in by for i in ['app','logo','back','forward','crumbs','view','view-graph','view-columns','search','level','zoom','zoom-pct','history-toggle','rail','rail-lenses','status','status-live','status-hint','canvas'])"
step "the bars and the canvas are there: $(q "len(n)") nodes"
until_dump "'on' in by['view-graph']['classes'] and by['status-live']['text'] == 'Live' and by['needs']['text'] == '1 needs you'"
until_dump "by['view']['box'][0] + by['view']['box'][2] <= by['search']['box'][0] and by['search']['box'][0] < by['needs']['box'][0] < by['level']['box'][0] < by['zoom']['box'][0] < by['history-toggle']['box'][0]"
step "the view switch is left of the search; then what needs you, the level, the zoom, History"
until_dump "any('card' in x['classes'] for x in n)"
step "the canvas draws its cards: $(q "sum(1 for x in n if 'card' in x['classes'])")"

ask '{"click":{"sel":"#view-columns"}}'
until_dump "'on' in by['view-columns']['classes'] and 'level' not in by and 'columns' in by"
step "a click on Columns switches the view; the level and the zoom are the graph's"
ask '{"key":{"key":"V"}}'
until_dump "'on' in by['view-graph']['classes'] and 'level' in by"
step "V steps back to the graph (v would step on to the Timeline)"

ask '{"dump":{}}'
before=$(q "by['zoom-pct']['text']")
ask '{"click":{"sel":"#zoom-in"}}'
ask '{"advance":{"ms":400}}'
until_dump "by['zoom-pct']['text'] != '$before'"
step "zoom in: $before -> $(q "by['zoom-pct']['text']")"
ask '{"click":{"sel":"#zoom-fit"}}'
ask '{"advance":{"ms":400}}'
until_dump "by['zoom-pct']['text'] == '$before'"
step "fit: back at $before"

ask '{"dump":{}}'
cam=$(q "by['canvas']['attrs']['camera']")
ask '{"wheel":{"sel":"#canvas","dy":-2,"ctrl":true}}'
ask '{"advance":{"ms":400}}'
until_dump "by['canvas']['attrs']['camera'] != '$cam'"
step "the wheel zooms: $cam -> $(q "by['canvas']['attrs']['camera']")"
cam=$(q "by['canvas']['attrs']['camera']")
ask '{"drag":{"from":"#status-hint","to":"#logo"}}'
ask '{"dump":{}}'
[ "$(q "by['canvas']['attrs']['camera']")" = "$cam" ] || { echo "smoke: a drag off the canvas moved it" >&2; exit 1; }
ask '{"drag":{"from":"#canvas","to":"#rail-lenses"}}'
until_dump "by['canvas']['attrs']['camera'] != '$cam'"
step "a drag pans: $cam -> $(q "by['canvas']['attrs']['camera']")"

ask '{"click":{"sel":"#history-toggle"}}'
until_dump "'on' in by['history-toggle']['classes']"
ask '{"key":{"key":"h"}}'
until_dump "'on' not in by['history-toggle']['classes']"
step "History's button and H toggle it"

ask "{\"snapshot\":{\"path\":\"$out/egui.png\"}}"
[ "$(head -c 4 "$out/egui.png" | tail -c 3)" = "PNG" ] || { echo "smoke: no picture" >&2; exit 1; }
step "a snapshot: $(stat -c %s "$out/egui.png") bytes"

echo "smoke: the egui driver works"
