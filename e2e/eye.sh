#!/usr/bin/env bash
# eye.sh LINE...: each LINE (the test driver's JSON, spec/ids.md) sent to the
# running `dev` window's dev eye (src/egui_deveye.vlt), one answer printed per
# line. The window must be `devenv shell -- dev`'s; a release has no eye.
set -eu
sock="${XDG_RUNTIME_DIR:?no runtime directory}/vatlas/dev.sock"
[ -S "$sock" ] || { echo "no dev eye at $sock: is \`devenv shell -- dev\` running?" >&2; exit 1; }
n=$#
printf '%s\n' "$@" | socat -t 30 - "UNIX-CONNECT:$sock" | head -n "$n"
