# vatlas: stable ids and the test driver

Every interactive element has an `id` that does not change between runs, so
a test (`vatlas --test-driver`) can name it. The shell's elements are DOM
elements (`src/ui.vlt`); the canvas's things are drawn by Vello, and the
driver lists them as nodes of their own (`src/driver.vlt`, `canvas_probes`).
Change an id here and in the source together: tests depend on them.

## The protocol

`vatlas --test-driver [--window] [SOURCE OPTIONS] [--size WxH]` reads one JSON
command per line on stdin and writes one JSON answer per line on stdout. It
exits at the end of stdin. Without `--window` there is no window and no GPU:
the document is laid out headlessly and painted by the CPU renderer. With
`--window` the real CPU window opens (for Xvfb and xdotool); never `--gpu`.

Time is a test clock: it moves only on `advance`, so every animation and timer
(motion frames, the chat's sync, the error log's expiry) is stepped by the
test. Facts from the source (the demo's commands, vpilot) still arrive in real
time: poll with `dump` until they show.

| Command | Answer |
|---------|--------|
| `{"dump":{}}` | `{"ok":true,"now":MS,"nodes":[NODE…]}` |
| `{"click":{"sel":"#id","mods":[]}}` | `{"ok":true,"id":ID,"at":[x,y]}` (`mods` optional) |
| `{"key":{"key":"Escape","mods":[]}}` | `{"ok":true}` |
| `{"type":{"text":"…"}}` | `{"ok":true}` (into the focused input) |
| `{"wheel":{"sel":"#canvas","dy":-1,"ctrl":false}}` | `{"ok":true}` (notches; `ctrl` zooms) |
| `{"move":{"sel":"#id"}}` | `{"ok":true,"id":ID,"at":[x,y]}` (the pointer moved there, no button: a hover) |
| `{"touchpad":{"sel":"#canvas","dy":-80,"ctrl":false}}` | `{"ok":true}` (a touchpad's scroll in pixels, 40 a notch) |
| `{"pinch":{"sel":"#canvas","delta":0.25}}` | `{"ok":true}` (fingers spread > 0: zooms in; closed < 0: out) |
| `{"drag":{"from":"#a","to":"#b"}}` | `{"ok":true}` |
| `{"drag":{"from":"#a","to":"#b","up":false}}` | `{"ok":true}` (the button let go outside the window: no release reaches the document) |
| `{"advance":{"ms":16}}` | `{"ok":true,"now":MS}` (in 16 ms frames) |
| `{"snapshot":{"path":"/x.png"}}` | `{"ok":true,"path":…,"size":[w,h]}` |
| `{"cut":{}}`, `{"cut":{"fail":"why"}}` | `{"ok":true}` (the source's subscription ends, or fails with that reason) |
| `{"rewinds":{}}`, `{"rewinds":{"fail":"why"}}`, `{"rewinds":{"wait":MS}}` | `{"ok":true}` (from now on the source's `as_of` answers, fails with that reason, or answers MS later on the test clock) |

The wheel, the touchpad and the pinch over the canvas go to the app as the CPU
window gives it winit's (`src/app.vlt`, `on_canvas`); elsewhere they scroll
what is under the pointer. Under the driver the source is held (`Cut`,
`src/driver.vlt`): `cut` ends or fails its subscription as a source would, and `rewinds`
says how its `as_of` answers.
The BDD Driver (`spec/driver.vlt`) sends these as id_vbdd's `Inject LINE`.

A failure is `{"ok":false,"error":"…"}` (a bad line, an unknown key, a
selector that matches nothing); the driver goes on.

A NODE is `{"id","tag","classes":[…],"text","box":[x,y,w,h],"visible"}` and,
while something moves, `"anim"`. Boxes are in window coordinates (CSS pixels).
`visible` is false for a node outside the window or the canvas.

A DOM node that has a `style` or `data-anim` attribute also carries
`"attrs":{"style":…,"data-anim":…}`, as written (present though empty: a
drawer at rest has `"style":""`, a still canvas `"data-anim":""`). `#canvas`'s
`attrs` hold `camera`: the camera on screen, its centre and its zoom in per
cent, to a tenth (`"652.0 391.0 112.5%"`), which moves with a flight while
`zoom-pct` shows the target at once.

Keys: `Escape`, `Enter`, `Tab`, `Backspace`, `Delete`, `ArrowUp/Down/Left/Right`,
`Home`, `End`, `Space`, or one character (`h`, `k`, `/`).
Mods: `ctrl`, `shift`, `alt`, `meta`.

### Selectors

`#id` (exact id), `.a` or `.a.b` (has every class), `tag`. A command acts on the
first *visible* match (else the first match), at the centre of its visible part.

### Animations (`anim`)

`data-anim` holds `NAME:PROGRESS` pairs, space-separated, progress linear from
0 to 1 in thousandths; nothing when still. `#app` carries all of them, the
canvas its own, each drawer its slide.

| Name | What | Length |
|------|------|--------|
| `camera` | the camera's flight (fit, zoom buttons, centre on a node) | 220 ms |
| `drawer-lenses`, `drawer-history` | a drawer sliding in or out | 160 ms |
| `pulse` | the attention ring on what needs you | 600 ms |

## The shell (DOM ids)

| Id | What |
|----|------|
| `app` | the whole window; `data-anim` with every animation |
| `logo` | the mark top left |
| `back`, `forward` | history of where you looked |
| `crumbs`, `crumb-{node id}` | the breadcrumbs, one per ancestor |
| `search` | opens the jump palette (⌘K) |
| `needs` | "N needs you": jumps to the next waiting thing |
| `zoom`, `zoom-out`, `zoom-pct`, `zoom-in`, `zoom-fit` | the zoom control; `zoom-pct`'s text is the zoom |
| `history-toggle` | opens the History drawer |
| `rail`, `rail-lenses`, `rail-saved` | the left rail, its lens button, saved lenses |
| `rail-lens-{slug}` | a lens on the rail (slugs below) |
| `canvas-box`, `canvas` | the canvas's box and the canvas itself |
| `status`, `status-live`, `status-hint` | the status bar, the live dot, the hint |
| `drawer-lenses` | the lens drawer |
| `drawer-pin`, `drawer-close` | pin, close (either drawer's header) |
| `drawer-lens-{slug}`, `drawer-lens-saved-{i}` | a lens, a saved lens |
| `drawer-add`, `drawer-draft`, `drawer-save` | a new saved lens: open, its query field, save |
| `kind-{kind}` | a kind's filter row (lowercase, spaces as `-`) |
| `drawer-history` | the History drawer |
| `span-1h`, `span-6h`, `span-today`, `span-7d` | its span |
| `history-live`, `history-close` | back to live, close |
| `history-lanes`, `lane-{i}`, `lane-errors` | its lanes (a host each, github, errors) |
| `ev-{lane}-{i}` | an event on a lane |
| `history-head`, `history-tip` | the rewind line, its tooltip |
| `popover`, `popover-{action}` | a node's action menu, one entry per action |
| `marked`, `marked-{action}`, `marked-clear` | the marked set's bar and batch actions |
| `empty`, `empty-clear` | nothing in this lens, clear the filter |
| `palette`, `palette-input`, `palette-count`, `palette-empty` | the jump palette |
| `hit-{node id}` | a palette result |
| `composer-box-{card}`, `composer-{card}`, `caret-{card}` | an open card's composer, its input, caret |
| `suggest-{card}`, `suggest-{card}-{i}` | the composer's `/` and `@` suggestions |
| `reason-{request}` | "Deny with a reason": the field |

Lens slugs: `all`, `waiting`, `running`, `today`, `repo`, `ticket`, `fleet`,
`saved-{i}`. Action slugs (as `--act` names them): `allow`, `always`, `deny`,
`interrupt`, `send`, `stop`, `start`, `fork`, `retry`, `edit`.

## The canvas (driver nodes)

| Id | Tag | What |
|----|-----|------|
| `node:{graph id}` | `node` | a laid-out thing: host region, slot, session card, artifact chip, a turn or tool call in an open card. Classes: its role (`region`, `container`, `card`, `chip`, `content`), its kind (`agent`, `host`, `slot`, `file` …), its state (`waiting`, `running`, `idle`, `stopped` …), `selected`, `open`. Text: its label. A node with a state also has `"attrs":{"data-state":STATE}` (`attr "#node:agent:s2" "data-state" "stopped"`: a selector cannot join an id and a class) |
| `hot:{action}` | `hot` | a clickable part of the canvas. Class: its verb (the part before `:`) |
| `canvas-text` | `text` | every line of text the canvas draws on screen, one a line (a card's title and latest line, a chat's prompts, replies, rows, folds): what `contains` reads |

Graph ids are the source's: `agent:s2` (demo), `agent:v…` (vpilot),
`file:src/x.vlt`, `perm:s2/2`. Hot verbs:

| Verb | What |
|------|------|
| `allow:{req}`, `always:{req}`, `deny:{req}` | a permission request's buttons (Deny opens the reason field) |
| `stop:{session}` | Stop: arms it (the card asks) |
| `stop!:{session}` | "Stop session": confirms |
| `start:{slot}` | start a session in an idle slot |
| `fork:`, `retry:`, `edit:` | a turn's branch actions |
| `send:{session}`, `compose:{session}` | the composer's send button, its box |
| `think:{key}` | fold or unfold a thought or tool output |
| `copy:{hash}` | copy a code block (the hash: FNV-1a of its text) |
| `hover:{turn}` | a turn's hover band (shows its actions) |
| `row:{id}` | a tool call's row |
| `reason:{req}` | the reason line under a denied request |
| `up:{session}`, `down:{session}` | scroll an open card's chat |
| `minimap` | the minimap: jump there |

## Running it

```sh
vatlas --test-driver --demo evening            # the scripted demo, still
e2e/driver-smoke.sh target/debug/vatlas         # open a card, Allow, Stop (in `check`)
e2e/vpilot-smoke.sh target/debug/vatlas vpilot  # the same against a throwaway vpilot
```
