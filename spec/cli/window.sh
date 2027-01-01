#!/usr/bin/env bash
# window.sh SECS PROGRAM ARGS...: PROGRAM ARGS on an Xvfb of its own (never
# the person's display) for SECS seconds, for the cli scenarios that open
# vatlas's real window (spec/features/cli.vlt). Prints "up SECS s" when the
# program was still running at the end (it is then interrupted), else
# "exited CODE"; then the program's output. Fails when it exited on its own
# with a code other than 0.
set -u
secs=$1
shift
dir=$(mktemp -d)
# Xvfb picks a free display and writes its number to fd 3.
Xvfb -displayfd 3 -nolisten tcp -screen 0 1600x1000x24 3>"$dir/display" 2>"$dir/xvfb.log" &
x=$!
for _ in $(seq 100); do
    [ -s "$dir/display" ] && break
    sleep 0.1
done
if [ ! -s "$dir/display" ]; then
    echo "no Xvfb: $(cat "$dir/xvfb.log")"
    kill "$x" 2>/dev/null
    rm -rf "$dir"
    exit 1
fi
# OpenGL there is Mesa's, in software (devenv.nix `VATLAS_XVFB_MESA`): an
# Xvfb has no GPU, and the host may have no driver at all (CI's runner).
if [ -n "${VATLAS_XVFB_MESA:-}" ]; then
    export __EGL_VENDOR_LIBRARY_FILENAMES="$VATLAS_XVFB_MESA/share/glvnd/egl_vendor.d/50_mesa.json"
    export __GLX_VENDOR_LIBRARY_NAME=mesa
    export LIBGL_DRIVERS_PATH="$VATLAS_XVFB_MESA/lib/dri"
    export LIBGL_ALWAYS_SOFTWARE=1
    export LD_LIBRARY_PATH="$VATLAS_XVFB_MESA/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
DISPLAY=":$(head -n1 "$dir/display")" timeout -k 5 -s INT "$secs" "$@" >"$dir/out" 2>&1
code=$?
kill "$x" 2>/dev/null
wait "$x" 2>/dev/null
if [ "$code" -eq 124 ]; then echo "up $secs s"; else echo "exited $code"; fi
cat "$dir/out"
rm -rf "$dir"
[ "$code" -eq 124 ] || [ "$code" -eq 0 ]
