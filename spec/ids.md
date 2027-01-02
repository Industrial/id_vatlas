# vatlas: stable ids and the test driver

Every interactive element has an `id` that does not change between runs, so
a test (`vatlas --test-driver`) can name it. The window's elements get their
id, classes, tag and text from one helper (`egui_ids::named`, below); the
canvas's things are painted marks, and the driver lists them as nodes of
their own (`src/probe.vlt`, `canvas_probes`).
Change an id here and in the source together: tests depend on them.

## The protocol

`vatlas --test-driver [--window] [SOURCE OPTIONS] [--size WxH]` reads one JSON
command per line on stdin and writes one JSON answer per line on stdout. It
exits at the end of stdin. Without `--window` there is no window and no GPU:
the frame is run headlessly (egui_kittest) and painted on the CPU. With
`--window` the real window opens (for Xvfb and xdotool).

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

The wheel, the touchpad and the pinch over the canvas go to the app as egui
gives them (`src/egui_canvas.vlt`, `turn_of`); elsewhere they scroll what is
under the pointer. Under the driver the source is held (`Cut`,
`src/probe.vlt`): `cut` ends or fails its subscription as a source would, and `rewinds`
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
| `view`, `view-graph`, `view-columns`, `view-timeline` | the view switch, first in the bar (classes `v-graph`, `v-columns`, `v-timeline`; `on` for the current one). Keys: `v` the next view, `V` the one before |
| `logo` | the mark, after the view switch |
| `back`, `forward` | history of where you looked |
| `crumbs`, `crumb-{node id}` | the breadcrumbs, one per ancestor (a session by its title, else as its card names it) |
| `search`, `search-hint` | opens the jump palette (⌘K); its hint, one line always: cut with an ellipsis where long breadcrumbs leave the box less than its 382 px (to 140) |
| `needs` | "N needs you": jumps to the next waiting thing |
| `attn` | the attention meter, in `needs` where its bell was: four bars filled by the attention debt (each open wait's minutes times what its delay costs; classes `attn level-{0..4}`: none, a minute's, five, twenty, more). No text |
| `level`, `level-fleet`, `level-host`, `level-session` | the level of detail (classes `l-fleet`, `l-host`, `l-session`; `on` where the camera is): every host, one host, one session opened. Graph view only |
| `zoom`, `zoom-out`, `zoom-pct`, `zoom-in`, `zoom-fit` | the zoom control; `zoom-pct`'s text is the zoom. Graph view only |
| `history-toggle` | opens the History drawer |
| `rail`, `rail-lenses`, `rail-saved` | the left rail, its lens button, saved lenses |
| `rail-lens-{slug}` | a lens on the rail (slugs below) |
| `canvas-box`, `canvas` | the canvas's box and the canvas itself (no `canvas` in the Columns view) |
| `columns`, `cols-head`, `columns-title`, `cols-hint` | the Columns view, in the canvas's box: its header, its heading, its keys |
| `cols-list`, `col-{0..4}`, `col-count-{0..4}` | the columns (Hosts, Sessions, Repositories, Branches, Files changed; class `focus` where the arrow keys are) and each one's count ("2": how many things it lists). A column lists what belongs to the pick in the column before it, and only what a session uses: the hosts with sessions, the picked host's sessions, the picked session's repositories, the picked repository's branches the session is on, the session's files of that repository |
| `cols-{graph id}` | a row: a host, session, repository, branch or file (class `crow`; `on` when picked, `at` where the arrow keys are) |
| `cols-new` | "+ New session on HOST" (first in Sessions; class `new`) |
| `cols-none` | in Hosts, when there is no host at all: "No host yet." (class `col-none`). A host without a session is a row like any other |
| `host-sys-{host id}` | in a host's row: its figures (class `host-sys`). "cpu 23% · mem 66%" (class `sys-text`) over two tiny bars (`sys-bars`: a `sys-bar` each, also `high` from 80%, `full` from 95%; its fill a `sys-fill`). Figures older than 10 s: "stale · 45s ago", and class `stale`. A host that says none: empty, class `none` |
| `host-card`, `host-card-title`, `host-card-note` | the picked host's figures, whole, at the top of Sessions above `cols-new` (none for a host without figures): its name, and "stale · 45s ago" when they are older than 10 s (then `host-card` has class `stale`; no `host-card-note` while fresh) |
| `host-card-{cpu,mem,load,up,disk,io,net}` | a figure of the card (class `sys-cell`; only those the host read): its label and what it says ("CPU 23%", "MEM 42/64 GB", "LOAD 1.23 · 0.98 · 0.80 · 16 cores", "UP 12d 19h", "DISK 71% /home", "IO ↓ 1 MB/s ↑ 256 KB/s", "NET ↓ 2 MB/s ↑ 340 KB/s"); CPU, memory and disk with a `sys-bar`, CPU and memory with their last readings beside it (`sys-spark`, a `sys-tick` each, 60 at most) |
| `cols-pane` | the pane at the right: the picked session, a picked file, or the New session form; `cols-empty` when nothing is picked. With a session it has class `chat` |
| `cols-chat` | the picked session's chat: a canvas, on which the graph's open card is painted (the same header, thread, request, composer; src/columns.vlt, `pane_marks`). What is in it is the canvas's: `hot:{action}` for its clickable parts (`hot:allow:{request}`, `hot:always:…`, `hot:deny:…`, `hot:stop:{card}`, `hot:stop!:{card}`, `hot:send:{card}`, `hot:cwd:{card}`), `canvas-text` for what it says, and the shell's text boxes over it (`composer-{card}`, `reason-{request}`, `cwd-{card}`). Esc interrupts the running session it shows |
| `cols-file-head`, `cols-file-path`, `cols-file`, `cols-file-none`, `cols-back` | a picked file: its path, what the calls that touched it kept (lines of class `dl`, `add`, `del`), Back to the chat |
| `cols-new-head`, `cols-new-title`, `cols-new-form`, `cols-new-from`, `cols-new-dir`, `cols-new-branch`, `cols-new-prompt`, `cols-new-slot`, `cols-new-none`, `cols-start`, `cols-cancel` | the New session form: its fields, the free slot it starts in or the line that there is none (then `cols-start` has class `off`), Start, Cancel. `cols-new-from` only when it was opened by "Start a new session here": which session it stands beside. `/cd PATH` as the first prompt is the directory, not a prompt |
| `timeline`, `tl-head`, `tl-span`, `tl-tide`, `tl-hint` | the Timeline view, in the canvas's box: its header, the window's length ("4 h"), what the fleet spends ("burn $0.90/h · $0.90 in the window · budget $2.00/h"), its keys |
| `tl-axis`, `tl-tick:{HH:MM}`, `tl-now`, `tl-now-handle`, `tl-follow` | the time axis, a tick on it (its label), the now edge ("now HH:MM"), the now edge's handle (dragged back, every view rewinds there), Now (back to following now, when panned away) |
| `tl-budget` | the budget's dashed line over the tide's bars (`Budget` nodes' `dollars_per_hour`) |
| `tl-lanes`, `tl-host:{host}`, `tl-lane:{session}` | the lanes' box (its text: the lanes in order), a host's heading, a session's lane (classes its state; `burning` while it spends) |
| `tl-bead:{session}`, `tl-knot:{id}`, `tl-tip` | how a thread ended (✓ ✕ ⏸ …), a turn, tool call or request on a lane, the tip over a hovered knot |
| `tl-you`, `tl-ask:{request}` | the You row: the person's waits, each tied to its thread (class `open` for one still waiting) |
| `tl-cause:{key}`, `tl-cause-card` | a rail over the threads of one cause ("id_vgateway#12 · 2 attempts"; class `open` when pressed), and its card: the cause, what it is for, each attempt |
| `tl-collide:{thing}` | a red cross where the last of two live sessions touched one file or branch |
| `tl-card`, `tl-chat` | the open card beside what it is open at, and its chat |
| `tl-then`, `tl-live` | rewound: the line at the time every view shows ("then HH:MM"), and Live, back to now |
| `tl-mark:a`, `tl-mark:b`, `tl-diff`, `tl-diff-said`, `tl-diff-close` | the marks a click on the axis drops (their time), and with both, what changed between them: its counts ("started 3 · ended 1 · spent $0.00 · merged 0"), who started (+) and ended (−); × lifts the marks |
| `status`, `status-live`, `status-hint` | the status bar, the live dot, the hint (the keys of the view that shows: the graph's, or the Columns view's "←/→ columns · ↑/↓ within · Enter picks · V graph") |
| `status-spend` | in the status bar, once the fleet has spent anything: "burn $0.90/h · today $0.90" (the last hour, since local midnight) |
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
| `composer-box-{card}`, `composer-{card}`, `caret-{card}` | an open card's composer, its input, caret (in the Columns view: the pane's chat's) |
| `suggest-{card}`, `suggest-{card}-{i}` | the composer's `/` and `@` suggestions |
| `reason-{request}` | "Deny with a reason": the field |
| `cwd-{card}` | a session's directory field (its chip clicked, or `/cd PATH` sent from its composer): its text box, over the painted field. The path, always this machine's, the field opened with is painted before the box (in `canvas-text`), and the box holds what is typed on after it, so its text is only that; Backspace in the empty box takes from the painted path. Enter asks vpilot to add the directory to the session (`cwd.enter`): the field stays and says `adding PATH · waiting for Claude Code` until the graph says the session has it (the field goes, the chip says the path) or that it was refused (`not added: WHY`, as when vpilot refuses: `cwd.enter@=refused`, `@=not-found`). Under the box, in `canvas-text`: what Enter does, for a session in a VM whose path to type, each added directory (`added  PATH`, and `in the VM: /work/dirs/NAME` where that is another path). Esc closes it |

Lens slugs: `all`, `waiting`, `running`, `today`, `repo`, `ticket`, `fleet`,
`saved-{i}`. Action slugs (as `--act` names them): `allow`, `always`, `deny`,
`interrupt`, `send`, `stop`, `start`, `fork`, `retry`, `edit`.

## The canvas (driver nodes)

| Id | Tag | What |
|----|-----|------|
| `node:{graph id}` | `node` | a laid-out thing: host region, slot, session card, artifact chip, a turn or tool call in an open card. Classes: its role (`region`, `container`, `card`, `chip`, `content`, `folder`), its kind (`agent`, `host`, `slot`, `repository`, `branch`, `file` …), its state (`waiting`, `running`, `idle`, `stopped` …), `selected`, `open`. Text: its label. The repositories, branches and files a host's live sessions use are chips (the chain), there whether a card is open or not; what no live session uses is no node. A folder's row is `node:dir:{source}\|{folder}`, and a file in a closed folder is no node. None in the Columns view |
| `link:{from}>{to}` | `link` | an arrow of the chain, from what uses to what is used (`link:agent:s2>branch:agent/s2-gw-expiry`, `link:branch:agent/s2-gw-expiry>file:src/proxy.vlt`; to a closed folder's row `link:{branch}>dir:…`). Class `lit` and the text `selected` while it is the selection's (drawn in the accent): the selected session's arrows, or the ones that start or end at the selected thing. None far out (the fleet level), where no arrow is drawn. Not clickable |
| `hot:{action}` | `hot` | a clickable part of the canvas. Class: its verb (the part before `:`). In an open chat's header `hot:cwd:{card}` is its directory chip (the session's directory, then each directory the graph says it was given, this machine's paths with ` · ` between, one line of `canvas-text`; a click opens the directory field, again closes it); in the open field `hot:cwdfield:{card}` is the path's box and `hot:newhere:{card}` "Start a new session here". In the Columns view the hotspots are the pane's chat's (`hot:allow:…`, `hot:stop:…`, `hot:send:…`, `hot:cwd:…`), in the pane |
| `canvas-text` | `text` | every line of text the canvas draws on screen, one a line (a card's title and latest line, a chat's prompts, replies, rows, folds; a host's figures on its region, each label and what it says a line: "CPU", "23%", "MEM", "42/64 GB", …, and "stale · 45s ago" before them when they are older than 10 s; their bars and the CPU's sparkline are no text, and far out only the CPU and memory bars are drawn): what `contains` reads. In the Columns view it is the text of the pane's chat |
| `notice:{node id}` | `notice` | under the driver, a desktop notification that would have been shown (nothing goes to D-Bus): one per thing that newly needs the person (`notice:perm:…`, `notice:agent:…`), stacked top right, always visible. Text: its summary, a newline, its body. A click is the notification's Show: the notice goes and the app flies to the node (drives `notify.show`). Not a DOM element: `move` and `drag` do nothing with it |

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
| `dir:{source}\|{folder}` | a folder's row among a host's files, under the branch (else the repository, else the session) they are of (`dir:branch:id_vatlas/agent/v01-work\|src/`): put its files away, or show them |

## Running it

```sh
vatlas --test-driver --demo evening            # the scripted demo, still
e2e/driver-smoke.sh target/debug/vatlas         # open a card, Allow, Stop (in `check`)
e2e/vpilot-smoke.sh target/debug/vatlas vpilot  # the same against a throwaway vpilot
```

## How the ids are read

An element gets its id, classes and tag from one helper, `egui_ids::named`
(src/egui_ids.vlt): the id is AccessKit's author id, the classes its class
name, the tag its HTML tag, the text its value, the box its bounds. The
driver (src/egui_driver.vlt, over egui_kittest) reads the dump from that
tree, then adds what the canvas draws. An element's text is what it shows
(its own words and those of the elements inside it).
