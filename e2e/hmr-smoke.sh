#!/usr/bin/env bash
# Hot patching end to end (docs/decisions/0002-hmr.md): start `dev` on an X
# server of its own, photograph the window, change a word the window shows in
# a `.vlt`, and photograph it again once dx has patched it: the window shows
# the new word, and it is the same process (no restart).
#
#   e2e/hmr-smoke.sh [egui|dioxus] [:DISPLAY]
#
# Inside devenv (`devenv shell -- hmr-smoke`): it needs dev, Xvfb, xwd and
# python3. The display defaults to :99, never the person's own. The edited
# file is put back however the run ends. $HMR_SMOKE_OUT keeps the pictures
# (before.png, after.png) and dev's log; by default a temporary directory.
set -euo pipefail
cd "${DEVENV_ROOT:-$(dirname "$0")/..}"

shell=${1:-egui}
display=${2:-:99}
out=${HMR_SMOKE_OUT:-$(mktemp -d)}
mkdir -p "$out"
case "$shell" in
    egui) file=src/egui_shell.vlt from='word "History"' to='word "Patched"' ;;
    dioxus) file=src/ui.vlt from='span { "History" }' to='span { "Patched" }' ;;
    *) echo "hmr-smoke: no shell $shell (egui, dioxus)" >&2; exit 2 ;;
esac
grep -qF "$from" "$file" || { echo "hmr-smoke: $file has no $from to change" >&2; exit 1; }
cp "$file" "$out/source.orig"

step() { echo "hmr-smoke: $*"; }

Xvfb "$display" -screen 0 1400x900x24 -nolisten tcp >/dev/null 2>&1 &
xvfb=$!
dev_pid=
cleanup() {
    cp "$out/source.orig" "$file"
    [ -n "$dev_pid" ] && kill -- "-$dev_pid" 2>/dev/null
    kill "$xvfb" 2>/dev/null
    wait 2>/dev/null
    true
}
trap cleanup EXIT INT TERM
export DISPLAY=$display
unset WAYLAND_DISPLAY
# What the window keeps between runs (its zoom, its view) stays here, not in
# the person's own state.
export XDG_STATE_HOME=$out/state

# dev in a process group of its own, so the cleanup stops dx and the window.
DEV_INTERACTIVE=false setsid dev --shell "$shell" --demo evening >"$out/dev.log" 2>&1 &
dev_pid=$!

# The window's process: the `vatlas` dx started (a descendant of dev; dx
# names its copy `vatlas-HASH`).
window_pid() {
    local p
    for p in $(pgrep '^vatlas'); do
        local a=$p
        while [ "$a" -gt 1 ]; do
            [ "$a" = "$dev_pid" ] && { echo "$p"; return 0; }
            a=$(awk '{print $4}' "/proc/$a/stat" 2>/dev/null || echo 1)
        done
    done
    return 1
}

shot() { xwd -root -silent -display "$display" >"$out/$1.xwd"; }

# The share of pixels that differ between two pictures (xwd, 32 bits a pixel),
# and the PNG of each (python3 only: zlib writes the PNG).
pictures() {
    python3 - "$out" "$@" <<'PY'
import struct, sys, zlib
out, names = sys.argv[1], sys.argv[2:]
def pixels(name):
    b = open(f"{out}/{name}.xwd", "rb").read()
    h = struct.unpack(">25I", b[:100])
    size, w, hh, bpl, ncolors = h[0], h[4], h[5], h[12], h[19]
    start = size + ncolors * 12
    return w, hh, bpl, b[start:start + bpl * hh]
def png(name, w, h, bpl, data):
    rows = b"".join(b"\0" + bytes(c for px in range(w) for c in (data[y*bpl+px*4+2], data[y*bpl+px*4+1], data[y*bpl+px*4])) for y in range(h))
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
    open(f"{out}/{name}.png", "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(rows, 6)) + chunk(b"IEND", b""))
a, b = pixels(names[0]), pixels(names[1])
if len(names) > 2:
    png(names[0], *a); png(names[1], *b)
diff = sum(1 for i in range(0, min(len(a[3]), len(b[3])), 4) if a[3][i:i+3] != b[3][i:i+3])
print(f"{diff / (a[0] * a[1]):.6f}")
PY
}

# Until the window is open and painted: a picture that is not all one colour,
# the same in two shots 2 s apart. The first (fat) build takes minutes.
step "dev --shell $shell: building and opening the window"
deadline=$((SECONDS + ${HMR_SMOKE_BUILD_S:-1200}))
until win=$(window_pid); do
    [ $SECONDS -lt $deadline ] || { tail -40 "$out/dev.log" >&2; echo "hmr-smoke: no window" >&2; exit 1; }
    kill -0 "$dev_pid" 2>/dev/null || { tail -40 "$out/dev.log" >&2; echo "hmr-smoke: dev ended" >&2; exit 1; }
    sleep 2
done
step "the window is pid $win"
until
sleep 2; shot a; sleep 2; shot b
[ "$(pictures a b)" = "0.000000" ] && [ "$(python3 -c "import sys; d=open(sys.argv[1],'rb').read()[-4000000:]; print(len(set(d[i:i+3] for i in range(0,len(d),4096))) > 2)" "$out/b.xwd")" = True ]
do
    [ $SECONDS -lt $deadline ] || { tail -40 "$out/dev.log" >&2; echo "hmr-smoke: the window never settled" >&2; exit 1; }
done
mv "$out/b.xwd" "$out/before.xwd"
step "the window is painted and still"

# The edit. dx sees the save and builds a patch; the window applies it.
patched_before=$(grep -c "vatlas hmr: patched" "$out/dev.log" || true)
sed -i "s/$(printf '%s' "$from" | sed 's/[][\/.*^$]/\\&/g')/$(printf '%s' "$to" | sed 's/[\/&]/\\&/g')/" "$file"
grep -qF "$to" "$file" || { echo "hmr-smoke: the edit did not take" >&2; exit 1; }
t0=$SECONDS
step "changed $from to $to in $file"
deadline=$((SECONDS + ${HMR_SMOKE_PATCH_S:-180}))
until [ "$(grep -c "vatlas hmr: patched" "$out/dev.log" || true)" -gt "$patched_before" ]; do
    [ $SECONDS -lt $deadline ] || { tail -40 "$out/dev.log" >&2; echo "hmr-smoke: no patch applied" >&2; exit 1; }
    sleep 1
done
step "the patch is applied after $((SECONDS - t0)) s"
until shot after; [ "$(pictures before after)" != "0.000000" ]; do
    [ $SECONDS -lt $deadline ] || { echo "hmr-smoke: the window did not change" >&2; exit 1; }
    sleep 1
done
sleep 1
shot after
share=$(pictures before after png)
now=$(window_pid || echo gone)
[ "$now" = "$win" ] || { echo "hmr-smoke: the window is pid $now now, was $win: it restarted" >&2; exit 1; }
step "the window changed ($share of its pixels) $((SECONDS - t0)) s after the edit, the same pid $win"
step "pictures: $out/before.png $out/after.png"
echo "hmr-smoke: hot patching works on $shell"
