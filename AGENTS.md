# Agent instructions

id_vatlas is one program in its own repository: a crate (`id_vatlas`, binary
`vatlas`) and a flake (package, overlay, checks). It is part of a set of `id_v*`
tools kept on each other's latest releases by
[equilibrium](https://github.com/Industrial/equilibrium).

Atlas is a native desktop graph browser for what coding agents do. The state
is one value (`Atlas`, `src/state.vlt`) changed by pure functions; Dioxus
Native owns the event loop and keeps that value in a signal; the canvas paints
a display list (`Mark`s, `src/scene.vlt`) with Vello. Effects (the source's
stream, commands) run on id_effect's runtime, started from the shell.

## Layout

| Path | What |
|------|------|
| `src/clock.vlt` | `AtlasClock`: the time every animation and timer reads (the real clock, or the test clock the driver advances) |
| `src/theme.vlt` | The colour tokens and the shell's fixed sizes (the canvas reads them, the CSS gets them as custom properties) |
| `src/icons.vlt` | The outline icons (24-unit SVG paths) and which one a kind, state, tool or action gets |
| `src/metrics.vlt` | Inter's advance widths, so the pure core measures text the way the painter draws it |
| `src/history.vlt` | The History drawer's lanes, spans, events and axis, from the log |
| `src/model.vlt` | Nodes, edges, kinds, deltas; applying them; `as_of` over a log |
| `src/lens.vlt` | The lenses and the view (node and edge ids) each one picks |
| `src/layout.vlt` | The containment layout: host regions, slot containers, session cards, artifact chips; a session's turns and tool calls are its content. What live sessions use (`live_uses`) is each host's chain: columns of repositories, branches and files right of its sessions, with the arrows between them (`Layout.chain`); a long column of files is rows by folder (`Folds`). What no live session uses is not laid out |
| `src/view.vlt` | The camera (pan, zoom, fit, centre on a box) and hit-testing (innermost box) |
| `src/actions.vlt` | Which actions a node offers |
| `src/chat.vlt` | An open session's chat beside the graph (blobs, partial text, folds, scroll), markdown blocks, the meter, the composer's suggestions and mentions |
| `src/nav.vlt` | Getting around: history, breadcrumbs, the level of detail (Fleet, Host, Session), the jump palette's search, marked sets and their batch actions, the minimap, what to notify, saved lenses |
| `src/query.vlt` | Saved lenses as Datalog: parsing, the graph's facts, rules run in order, the lens file |
| `src/scene.vlt` | The display list: graph + layout + camera → `Mark`s at five levels of detail (fleet, hosts, glance, open, deep), culled to the screen; the palette |
| `src/paint.vlt` | Marks → any anyrender scene (GPU or CPU); text with parley and the embedded font |
| `src/state.vlt` | The app state and every transition (select, drag, rewind, receive …) |
| `src/common.vlt` | The error types |
| `src/source.vlt` | `AtlasSource` and the scripted source (log, subscribers, live script) |
| `src/commands.vlt` | `AtlasCommands` and the scripted vpilot |
| `src/vpilot.vlt` | vpilot's local API as source (polled `list` → facts) and as commands |
| `src/graph.vlt` | id_effect_graph's Graph service as source (watch with resume, as_of), commands through vpilot |
| `src/mesh.vlt` | Another host's vpilot 0.8 over the mesh: its graph read and followed (`Pilot.query`, `Pilot.watch`, a hello heartbeat), its acts (`Pilot.act` through id_vpilot's client), the link (online, reconnecting, offline) |
| `src/fleet.vlt` | Several sources as one: the merge (an id belongs to the first member that asserts it), routing commands to the member that owns the node, `--demo fleet` |
| `src/demo.vlt` | The demo fleet's history and live script; the target morning (`--demo target`, docs/mockups/target) |
| `src/wiring.vlt` | What a shell is wired to (`Wiring`, `Shared`, the desk), the shortcuts (`shortcut`), the view switch, the status bar's lines: every shell's |
| `src/probe.vlt` | The test driver's commands and answers (`Cmd`, `Probe`, `command_of`, `dump_json`), the canvas's probes, selectors and aims: every driver's |
| `src/picture.vlt` | A shot (`Shot`), PNG, pixel helpers, the demo wirings a picture is taken of |
| `src/ink.vlt` | The painters' shared geometry (crisp lines, arrow heads, dashes, where a glyph sits) |
| `src/ui.vlt` | The Dioxus shell (feature `dioxus`): the components (`rsx!`) and the wiring to the effects |
| `src/dx_columns.vlt` | The Dioxus shell's Columns view markup |
| `src/dx_window.vlt` | The Dioxus shell's CPU window (Blitz on softbuffer), its wheel and focus |
| `src/columns.vlt` | The Columns view (`ViewMode::Columns`, the top bar's view switch): `view` renders in the canvas's box in place of the canvas. Hosts › Sessions › Repositories › Branches › Files changed from the same graph and layout (`Layout.homes`, `Layout.places`), each column what belongs to the pick before it and only what a session uses (`layout::uses`: session → repository → branch → file, read from the graph alone), the picked session's chat, request and composer in the pane (the canvas's hotspots: `hotted`, `ui::hot_effect`), a picked file, and the New session form (`launch` into a host's idle VM slot). Its state is `Atlas.cols` |
| `src/cpu.vlt` | The window's renderer: the CPU (default) or `--gpu`; on the CPU one vello_cpu scene for the shell and the canvas (the canvas's custom fill painted as our marks), shown through softbuffer |
| `src/canvas.vlt` | The Blitz custom paint source for `--gpu`: our Vello renderer into a wgpu texture |
| `src/shot.vlt` | The headless screenshot (the window's CPU renderer into an image) and its test |
| `src/driver.vlt` | `--test-driver`: JSON commands on stdin (dump, click, key, type, wheel, drag, advance, snapshot), headless or in the window; the canvas's things as nodes |
| `src/egui_*.vlt` | The egui shell (feature `egui`, `--shell egui`), all Voltaic: its files, seams and owners are in docs/decisions/0003-egui.md. `egui_look` (theme, fonts), `egui_ids` (`named`: an element's id), `egui_box` (`Piece`: a flex box), `egui_paint` (marks → epaint shapes), `egui_raster` (meshes filled on the CPU), `egui_edge` (the hub, the effects), `egui_shell` (the frame and the bars), `egui_canvas` (the Graph view), `egui_columns`, `egui_overlays`, `egui_drawers` (phase 2's), `egui_shot`, `egui_app`, `egui_driver`, `egui_hmr` (dx's hot patches under `dev`, docs/decisions/0002-hmr.md) |
| `src/cli.vlt` | Options and usage |
| `src/app.vlt` | `main_code`: the window, the test driver or a screenshot, of the shell `--shell` picks (`window_by`, `driven_by`, `shot_by`) |
| `spec/ids.md` | Every stable id, the canvas's node and hot ids, the driver's protocol and `data-anim` |
| `e2e/` | Smokes over `--test-driver`: the demo (`driver-smoke.sh`, in `check`), a throwaway vpilot with a stand-in claude (`vpilot-smoke.sh`); hot patching in `dev`'s window on a private Xvfb (`hmr-smoke.sh`, `devenv shell -- hmr-smoke`) |
| `assets/` | The shell's CSS, the Inter and JetBrains Mono fonts and their licences |
| `docs/decisions/` | Decisions and their spikes (0001: the chat is drawn by Vello, its composer is the DOM) |
| `docs/design/target-ui.md`, `docs/mockups/target/` | The target UI's spec and its pictures: what a screenshot is compared with |
| `src/lib.rs`, `src/main.rs` | `include!`s of the generated Rust, and the entry point |
| `spec/model.vlt` | The interaction model, as id_vbdd's `Model`: every handler, event, timer, animation and CLI option, each with a stable id, its source, states (and keyframes); the denominator of e2e coverage |
| `spec/lint.vlt` | Its lint (a test): every way into the app in `src/*.vlt` must be in the model, and every entry must still exist |
| `spec/driver.vlt` | The vatlas Driver (id_vbdd's `Driver`): `vatlas --test-driver` over its JSON lines, on a fixture (the demos; a throwaway vpilot daemon whose claude and vagent are stand-ins, as source by socket or by Graph service (`graph-noblobs`: one that cannot keep long texts); none); headless, or `--window` on an Xvfb of its own (the run's mode, or a fixture `NAME+window`) |
| `spec/steps.vlt`, `spec/suite.vlt` | Step helpers; the suite (model, one line per area, every change) and its judgement |
| `spec/features/AREA.vlt` | The scenarios, one file per area (canvas, cards, composer, permissions, session-acts, lenses, history, fleet, keyboard, views, animations, cli) |
| `spec/play/`, `spec/standin/` | The stand-in claude (id_vpilot's, A4's) and the scripts it plays for the vpilot fixtures (permission, idle, cards: a turn with every kind of tool, dialog: held at the trust dialog); the stand-in vagent, a microVM that stays up |
| `spec/cli/window.sh` | The cli scenarios' real window: a program on an Xvfb of its own for a few seconds |
| `changes/NNNN-slug.vlt` | Change files: the scenarios a change adds run expected-fail until it is `implemented` |
| `tests/spec.rs`, `tests/vbdd.rs` | The spec's own tests (lint, driver, suite); the scenario runner (`devenv shell -- bdd`) |
| `spec/ids.md` | The element ids scenarios select, and the model entries each drives |
| `build.rs` | Compiles `src/*.vlt` into `OUT_DIR`, `spec/*.vlt`, `spec/features/*.vlt` and `changes/*.vlt` beside it (a `mod.rs` listing the last two), with `voltaic-driver` |
| `nix/package.nix` | The package, from `Cargo.lock` alone, wrapped with the dlopen'd libraries |
| `devenv.nix` | The development environment; `flake.nix` never imports it |

## Commands

Run everything through devenv; nothing else is assumed on PATH.

```sh
devenv shell -- check       # fmt, clippy -D warnings, tests (under coverage), cargo package
devenv shell -- coverage    # the tests under cargo-llvm-cov: target/coverage/table.md, the gate
devenv shell -- check-nix   # alejandra, nix flake check (the package with its tests)
devenv test                 # both: the CI gate
devenv shell -- cargo run -- --screenshot /tmp/vatlas.png   # look at it
devenv shell -- cargo run -- --test-driver --demo evening  # drive it (spec/ids.md)
devenv shell -- bdd         # the BDD scenarios (id_vbdd): report, coverage; fails on FAIL or XPASS
devenv shell -- bdd run --filter permissions [--mode window]   # some of them; `bdd tree`, `bdd change new SLUG`
devenv shell -- ci          # every job of .github/workflows/ci.yml, in order: run it before a push
```

Line coverage is gated (`bin/coverage`, the CI job `coverage`): the gate is the
last baseline rounded down, so it cannot drop; the target is 95%. Generated
Rust has no line map, so each `OUT_DIR/X.rs` counts as `src/X.vlt`, and
`#[cfg(test)]` items (test blocks, test helpers) are left out. Raise the gate
in `bin/coverage` when tests lift the total; never lower it.

## Rules

- Source is Voltaic (`.vlt`) on id_effect. The pure core (model, lens, layout,
  view, actions, scene, state) has no Rust hatches and is where behaviour
  changes go, with a `test` block in the file they touch.
- Verbatim Rust (`= rust` bodies) is allowed only where Voltaic cannot say it,
  and stays thin glue:
  - `src/ui.vlt`: `rsx!` markup, Dioxus hooks and event handlers, spawning
    the source's stream on id_effect's runtime (Dioxus owns the event loop). Also
    the clipboard (arboard), desktop notifications (notify-rust, on the graph
    runtime's blocking pool) and appending to the lens file.
  - `src/canvas.vlt`: the `CustomPaintSource` impl and wgpu texture plumbing
    (and `ATLAS_CAPTURE`, which writes the first GPU frame as a PNG).
  - `src/cpu.vlt`: the CPU image renderer and its painter (anyrender traits).
  - `src/shot.vlt`: building a Blitz document headlessly and compositing.
  - `src/app.vlt`: the CPU window (Blitz's application on softbuffer) and
    `dioxus_native::launch_cfg` for `--gpu`.
  - `src/vpilot.vlt`: the Unix socket call, JSON parsing and request lines
    (serde_json), the wall clock for the time a poll saw something.
  - `src/mesh.vlt`: dialling the mesh (QUIC, the cookie's handshake, the
    pump), the RPC calls, JSON, the loopback test against a real vpilot daemon.
  - `src/fleet.vlt`: forwarding members' streams into the merged log.
  - `src/app.vlt` also: `--act`'s wait-then-act, run on the graph runtime,
    and `--test-driver --window`'s stdin lines as the window's user events.
  - `src/driver.vlt`: feeding the document Blitz events, reading its tree
    for `dump`, stdin lines (on the graph runtime's blocking pool, into an
    id_effect queue), JSON.
  - `src/clock.vlt`: the wall clock and id_effect's `TestExecutor` behind
    `AtlasClock`.
  - `src/graph.vlt`: the RPC client on its own tokio runtime (tokio-tungstenite
    needs one), connect with a bearer, Datum → statement, the loopback test server.
- No hand-rolled threads, loops or retries: use id_effect's streams, queues
  and effects.
- Never attach `onwheel` or read element coordinates: Blitz 0.2 leaves wheel
  data and `element_coordinates` unimplemented (they panic). The wheel and
  the pinch come from winit instead: the CPU window (`src/app.vlt`) takes
  them while the pointer is over the canvas and offers a `ui::Wheel` to an
  id_effect queue the app reads (`--gpu` has no wheel zoom). Pointer positions
  are client coordinates minus the canvas origin (`canvas_left`/`canvas_top`
  in `src/ui.vlt`, read from `src/theme.vlt`'s `rail_w` and `top_h`, which the
  CSS gets as `--rail-w`/`--top-h`): change sizes in `theme.vlt` only.
- Voltaic, id_effect, Dioxus and the Blitz/anyrender/vello crates are pinned
  exactly (`=x.y.z`): they move together. Bump deliberately, run the full gate
  and look at a screenshot.
- `Cargo.lock` is committed and is what Nix builds from; never hand-edit it.
- The window renders on the CPU unless `--gpu`: Vello's GPU compute hung
  amdgpu/radv (a ring timeout, the desktop frozen). Never make the GPU the
  default again, and never open the GPU window (or `ATLAS_CAPTURE`) on a
  machine someone works on to test it; use a headless Weston with
  `--renderer=pixman` (README).
- A new handler, key, hotspot, graph kind or edge, timer, animation or CLI
  option needs its entry in `spec/model.vlt` in the same change (and a
  removed one loses it): the model lint (`cargo test --test spec`) fails
  otherwise and prints each missing or stale one. `spec/lint.vlt`'s only
  Rust is reading `src/*.vlt` in its test.
- Scenarios go in `spec/features/AREA.vlt` (an area is one line in
  `spec/suite.vlt`; keep shared files to that line). Every `when` names the
  model ids its act exercises. New work starts with a change file
  (`changes/NNNN-slug.vlt`, `bdd change new SLUG`) and its scenarios, red
  (expected-fail) until the change is `implemented`. The Driver keeps every
  process in a scratch root of its own: never the person's vpilot, fleet
  file, lenses, D-Bus or display (the window mode runs its own Xvfb).
- Every animation and timer reads `Wiring.clock` (`src/clock.vlt`), never
  `Instant::now` or a bare sleep, so the test driver can step it. Interactive
  elements get a stable `id`; list a new one in `spec/ids.md`.
- Tests must not open a window or need a GPU: the screenshot test renders with
  vello_cpu and the embedded font.
- Keep the binary name `vatlas` (it was `atlas` before 0.10.0; nixpkgs has another `atlas`, so there is no alias).
- Commits are conventional (`feat:`, `fix:`, `chore:` …): equilibrium picks the
  next release version from them.

## Backends

`AtlasSource` and `AtlasCommands` are capabilities. Implementations:

- scripted (`src/source.vlt`, `src/commands.vlt`): the demo fleet, `--demo`;
- vpilot (`src/vpilot.vlt`): Industrial/id_vpilot's local API, v0.3. The
  source polls `list` once a second (`Schedule::spaced`) and appends what
  changed to its own log, which answers `subscribe` and `as_of`; the commands
  are `send`, `answer`, `stop`, `start`, and (vpilot 0.7) `fork`, `retry` and
  `edit`, a turn named by its `prompt_uuid` (branches: the new session is
  `forked_from` a turn, its first turn `retries` or `edits` one; it sits
  beside the session it came from).
  The default when
  `$XDG_RUNTIME_DIR/vpilot/api.sock` exists, or with `--vpilot SOCKET`;
- graph (`src/graph.vlt`): id_effect_graph's Graph service over WebSocket
  (vpilot v0.4+ serves it on `ws://127.0.0.1:7817/rpc/ws`; the mapping follows v0.7.0, bearer in
  `$XDG_RUNTIME_DIR/vpilot/graph.token`). One Datalog query (every statement
  the caller reads), watched with resume from the last cursor, reconnecting
  every 2 s (`Effect::retry` + `Schedule::spaced`); `as_of` is the same query
  at a valid time. The token file is read again at every connect (vpilot
  writes a new one at each start). The mapping follows vpilot's graph
  contract (its README, "The graph"): a Session is an Agent, its state read
  from its open edges (`waits_for`: waiting on you, `working_on`: running,
  else waiting for a prompt); Atlas shows the live part (no ended sessions,
  answered requests; a live session keeps its whole chat: turns, messages,
  thoughts, tool calls and results, usage). Long texts come from vpilot's
  `/blobs/HEX` beside the graph (`AtlasSource::blob`), what is being written
  from vpilot's `watch` on its socket (`AtlasSource::partials`). The default when the token file
  exists. Commands go to vpilot's socket, addressed through the graph's
  sessions (`id`; a request's `session` edge).
- mesh (`src/mesh.vlt`): another host's vpilot 0.8 daemon over id_effect's
  process mesh (`--remote NAME=HOST[:PORT]`, the fleet file). Atlas dials it
  as a node of its own: QUIC with mutual TLS, built from the mesh directory
  (vpilot's `STATE/vpilot/mesh` by default: certificate, pinned `peers`,
  `cookie`) through id_vpilot's public `mesh::` helpers. The graph is read
  once (`Pilot.query`, in windows) and followed with `Pilot.watch`, resumed
  after its cursor. A `Pilot.hello` every 5 s notices a host that stopped
  answering. Any failure dials again every 2 s. Each source keeps a `Link`
  (online, reconnecting, offline) and overlays it on its Host node; a host
  never reached gets a stand-in (`atlas:host/NAME`). Acts are id_vpilot's
  `mesh::remote_requested` (an SSHSIG by `ssh-keygen`, namespace `vpilot`),
  and a refusal is `CommandError::Refused` in the daemon's words;
- fleet (`src/fleet.vlt`): several members (this host's graph or vpilot,
  "here", and one mesh source per remote) as one `AtlasSource`. Each
  member's batches are forwarded into one log, and an id belongs to the
  first member that asserts it (another member's facts and `Gone` for it
  are dropped). `FleetCommands` sends an action to the member that owns its
  node.

`race` in id_effect is first-*success*: a failure does not end it. For a
timeout use `timeout_fail`, and to stop at the first exit of either side use
`race_first`.

Tests never touch a real socket other than a path nobody listens on; the graph
tests serve their own Graph service on loopback.

## Releases

A tag `vX.Y.Z` is a release. equilibrium cuts them: after its own work merges, it
opens a release pull request (`chore(release): vX.Y.Z`: Cargo.toml's version,
Cargo.lock, CHANGELOG.md), and once that merges it pushes the tag. `publish.yml`
then checks the tag against Cargo.toml's version, creates the GitHub Release,
attaches the binary, .crate and SBOM, and publishes to crates.io. Tags are not
signed. Flake consumers pin the tag (`github:Industrial/id_vatlas/vX.Y.Z`), and
equilibrium moves that pin.
