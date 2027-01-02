# Changelog

## 0.18.0

### Features

- feat(timeline): a third view, time × cause × attention (#108) (999f4d0)

## 0.17.2

### Fixes and other changes

- chore(deps): bump 3 dependencies to their latest releases (#105) (cd128d8)

## 0.17.1

### Fixes and other changes

- fix(test): dependencies optimised in debug builds, so a flying camera's frames stay fast (#102) (e61029d)

## 0.17.0

### Breaking

- feat!: egui is the only window (graph host lists, Columns add at the foot, PR links; Dioxus removed; HMR past 8 patches) (#98) (f4fea69)

## 0.16.0

### Features

- feat(egui): hot patching in the egui shell; dev opens it, on devenv's Mesa (#96) (bea6d18)

## 0.15.1

### Fixes and other changes

- chore(deps): bump id_vpilot to v0.14.0 (#94) (5de5c03)

## 0.15.0

### Features

- feat(egui): phase 2 (b), the Graph view's interaction (#91) (68456a7)

## 0.14.0

### Features

- feat(egui): the Columns view, its chat, composer and New session form (package a) (#86) (507e34a)

## 0.13.0

### Features

- feat(egui): phase 1, the foundation: the shells side by side, the egui shell in Voltaic on glow (#84) (0773612)

## 0.12.2

### Fixes and other changes

- fix(chat): a directory is added by vpilot, by its host path, and on the chip once Claude Code has it (#80) (a7203ec)

## 0.12.1

### Fixes and other changes

- chore(deps): bump 2 dependencies to their latest releases (#78) (630d6bd)
- test(spec): the tool result scenario clicks once the turn holds (#76) (fa56da1)

## 0.12.0

### Features

- feat: the chain, the Columns view, host figures, one chat painter; id_vpilot v0.11.0 (#74) (0fb2459)

## 0.11.1

### Fixes and other changes

- chore(deps): bump 3 dependencies to their latest releases (#71) (ece9205)
- test(spec): history scenarios (#69) (e3f77a1)
- test(spec): cli scenarios (#68) (d600c77)
- test(spec): animations scenarios (#65) (8e0ca38)
- test(spec): cards scenarios (#67) (26ca1c3)
- test(spec): canvas scenarios (#66) (d7f6fa2)
- test(spec): keyboard scenarios (#64) (bb05e0c)

## 0.11.0

### Features

- feat: vatlas --test-driver: JSON commands on stdin, a test clock, stable ids (#59) (d11785e)

### Fixes and other changes

- chore(deps): bump id_vpilot to v0.9.0 (#61) (c65768a)
- test(spec): the interaction model and its source lint (#57) (a3a6399)
- ci: line coverage, gated at today's baseline (81%) (#56) (f6b0d54)

## 0.10.0

### Breaking: the program is `vatlas`

The binary is now `vatlas`, not `atlas`. Scripts, launchers and keybindings
that call `atlas` must call `vatlas`. There is no `atlas` alias, because
nixpkgs already has an `atlas` (Ariga's schema tool).

- The window title, the app id (Wayland app_id, X11 WM_CLASS) and `--help`
  say vatlas. Log lines start with `vatlas:`.
- The config is in `$XDG_CONFIG_HOME/vatlas/` (`fleet`, `lenses`). While a
  file is only in `~/.config/atlas/`, it is read from there, and lenses are
  added to it.
- Sessions started from vatlas get branches named `vatlas/<ms>`. Its mesh
  node is `vatlas-<pid>@<host>`.
- The release binary is `vatlas-vX.Y.Z-x86_64-linux`.

### Branch edges, composers, zoom

- **Branch edges point at their turn** (#30). A fork, retry or edit leaves
  its card with its label just above it. In an open chat it ends at the row
  of the turn it forked at or redoes, with an arrow. On a closed card the
  ends spread down its side. The branch column stands 56 px clear of the
  session, and the curves draw over the region fill.
- **A composer for every open card** (#23). Each open card on screen takes
  its own text. A chip dropped on any composer is mentioned in that draft.
- **Wheel and pinch zoom** (#4). The wheel zooms about the pointer. Over an
  open chat that is longer than its card, it scrolls the thread instead.
  Ctrl+wheel and a pinch always zoom. Pinch comes through winit on macOS
  only. `--gpu` has no wheel zoom.

The boards still differ from the target by 0.31 %, 0.27 % and 0.43 %. Idle
stays at 0.18 % CPU with flat memory.

### Features

- feat: branch edges point at their turn, a composer per open card, wheel and pinch zoom; the program is vatlas (#52) (1ad4a9e)

### Fixes and other changes

- chore(deps): bump id_vpilot to v0.8.4 (#54) (e025671)

## 0.9.3

### Idle and memory, Stop

0.9.2 still used about two cores and grew about 4.5 MB/s with nothing
happening, until the 6 GB cap killed it. Measured over 5 minutes in a real
window, against vpilot here and another over the mesh: 190 % CPU and
388 → 1747 MB before, 0 % and a flat 71 MB after.

- Blitz 0.2 asks for another frame after every frame while the page has
  a `canvas`. The window now paints only when something happened since
  its last frame (an input, a resize, the app rendering again).
- An open session whose partial stream ended at once (a source with no
  `watch`, a refused socket) was followed again at every render: a
  render, and a new follower, each frame. It is now tried again only
  when the graph moves.
- Blitz 0.2 makes a new anonymous box for bare text in a flex container
  at every layout and never frees the old one: 9 nodes per render. The
  shell's text in flex containers is now in spans. A test re-renders each
  board and checks that the document keeps its size.
- **Stop asks first**: Stop on an open card shows *Stop session* beside it,
  and only that stops the session. Stop again (or a double-click that lands
  on it) takes it back.
- **After Stop** the camera fits what is left.
- **Chips keep their names** below 75 % while they are tall enough for
  9 px text.
- A file or a commit left behind by a session that went is no longer drawn
  in an *elsewhere* region with no host.

### Fixes and other changes

- chore(deps): bump id_vpilot to v0.8.3 (#50) (6f0f6ad)
- fix: an idle window is idle (0 % CPU, flat memory); Stop asks first (#48) (ef2304d)

## 0.9.2

The follow-ups from 0.9.0's live test (#39). They missed 0.9.1, which
carried only the vpilot 0.8.1 bump. They were checked in a real window and
against throwaway vpilot 0.8.1 daemons. The three boards still differ from
the target by 0.31 %, 0.27 % and 0.43 %.

- **Forks keep their past**: an opened fork shows its parent's turns up to
  the fork point (vpilot's `forked_from` turn) under *Inherited from …*,
  then *forked here* and its own turns. A fork of a fork follows up.
- **Interrupted turns keep their reply**: what was being written when Esc
  came stays as the turn's reply, marked *interrupted*. Text being written
  is drawn as markdown, not raw.
- **The composer scrolls**: a long draft moves left so its end and a caret
  stay in view (Blitz 0.2's input neither wraps nor scrolls).
- **Always for …** uses the rule vpilot 0.8.1 says the prompt offers
  (`always_rule`, e.g. `cargo test *`). Atlas's own guess stays the fallback.
- **Small labels**: a collapsed card says its state from 75 % up, the same
  as a local card. An edge label beside a collapsed card is left out when
  a chip sits too close for it. The status bar's *As of* is in the local
  zone, the same as History.
- Stop and a marked Stop were re-run over the mesh and work. The four 0.7
  README screenshots (waiting, deep, hosts, fleet) are re-rendered.

### Fixes and other changes

- chore(deps): bump id_vpilot to v0.8.2 (#45) (eff65d2)
- fix: the 0.9.0 live-test follow-ups (#39) (#43) (9a46dd5)

## 0.9.1

### Fixes and other changes

- chore(deps): bump id_vpilot to v0.8.1 (#41) (5324148)

## 0.9.0

1:1 with the target design (#34, docs/design/target-ui.md). The three boards
of `--demo target` at 1440x900 now differ from the target pictures in 0.31 %
(main), 0.27 % (lenses) and 0.43 % (history) of their pixels (ΔE00 > 5;
SSIM 0.964, 0.971, 0.966). What is left is listed with its reason in
docs/design/target-remaining.md. The README shows each board beside its
target, with a heat map.

- **The look, to the pixel**: strokes on whole pixels, the dot grid in the
  target's phase, scene text on the target's baselines, the open card's
  bubble, thread, tool rows and permission block on the target's rows, edges
  as S-curves with their labels in the bends, and the shell's top bar,
  breadcrumbs, drawers, status bar and History lanes on the target's
  measurements. A prompt's fork, retry and edit show on hover only.
- **Keyboard**: the shortcuts (`[`, `H`, `1`–`6`, ⌘K, BackSpace) work with
  nothing focused, each handled once, innermost first. In the composer they
  are text. Esc closes the palette, then a drawer, then interrupts a running
  turn, then closes the selected card. The palette takes typing as soon as
  it opens. Each session keeps its own composer draft, and *Deny with a
  reason* opens its field with the focus in it.
- **Motion**: drawers slide 160 ms ease-out, the camera flies 220 ms on
  open, back and fit (a resize carries the flight), and the minimap's dot
  pulses once on a new event. A screenshot has no motion.
- **Needs you**: counts only pending permissions and questions. A session
  that waits for your next prompt stays *waiting* without counting. The pill
  flies to the oldest request and opens it.
- **Details row**: an open card's thread ends with a folded *Details* row
  holding the properties the inspector used to show (spec §4.6).
- **Fleet look**: the right column as the target draws it (muninn's card
  without a slot outline, regions and cards on the target's columns, github
  under mimir). A reconnecting host is drawn offline. A remote host's
  subtitle says only where it lives, and far out a region's name stays
  inside its box. `--demo fleet` shows mimir over the mesh, never reached.
- **History**: `--drawer history --demo target` opens rewound to s2's push
  request, as a click on its marker would, with the playhead's tooltip and
  the status bar's amber *As of*. Events spread over the six hours as in the
  target.
- **Errors**: an error replaces the status-bar hints in red for 6 s, then
  goes to History's log; the same failure twice is shown twice.
- **Window**: it opens framed as the target. A resize keeps the canvas's
  top-left corner where it was.
- Fixes from the live test against vpilot: Stop, the deny reason, the
  transcript of a session in vpilot's own worktree (titled by its
  repository), markdown in replies.
- The package's source holds the target pictures, so `nix flake check` runs
  the tests that compare with them.

## 0.8.0

M6, the fleet over the mesh (#35): Atlas shows other hosts' vpilot
daemons beside its own, live, and acts on them.

- `--remote NAME=HOST[:PORT]` (repeatable; port 7818) adds another host's
  vpilot 0.8 daemon over id_effect's mesh. `--mesh-dir DIR` and `--key FILE`
  default to vpilot's own. The fleet file (`$XDG_CONFIG_HOME/atlas/fleet`,
  or `--fleet FILE`) holds the same settings, one per line.
- Every source's graph is merged into one picture, one host region per host.
  Remote hosts look the same as local ones; only the region's subtitle says
  where they live (*over the mesh · 100.64.0.7:7818*, or *here*).
- Remotes are live through `Pilot.watch`, resumed after the last cursor. A
  hello every 5 s notices a host that went away, and Atlas dials again every
  2 s. Each host region and its status-bar entry say *online*,
  *reconnecting* or *offline*, in the target UI's offline style. A host
  never reached gets a stand-in region that says why.
- Send, answer (allow, always, deny), interrupt, stop, fork, retry, edit and
  start go to the daemon that owns the node. A remote one is an operator's
  `Pilot.act`, signed with the key. A refusal shows in the status bar in the
  daemon's words, e.g. *Stop on work · 2 refused: testb: the signature is not
  by an operator's key*.
- `--act ACTION --on ID [--text T]` performs one action through the same
  sources and commands without a window, and prints what the status line
  would say.
- `--demo fleet` is two hosts, each its own source, merged. `--demo` alone
  (or `--demo evening`) is the one-source demo as before.


## 0.7.0

M7, the target UI (#32, docs/design/target-ui.md): Atlas looks like the
pictures in docs/mockups/target.

- The look is near-black with a `#86AEFF` accent, set in one place
  (`src/theme.vlt`) for both the canvas and the shell's CSS. Text is Inter
  and JetBrains Mono.
- A 56 px icon rail replaces the left pane. `[` opens the lens drawer over
  the graph, never moving it. The drawer lists six lenses, keyed `1`–`6`:
  *Everything*, *Waiting on me*, and the new *Running now*, *Changed today*
  and *By repository*, plus *By ticket*. Below them are saved lenses and the
  kinds with their counts.
- History moves into a bottom drawer (`H`, or the History button). It has a
  lane per host and one for github over 1 h, 6 h, today or 7 d, showing
  when sessions ran and what happened. Click to rewind; *Back to live*
  returns.
- The inspector column is gone. A selected thing gets a popover instead,
  and the canvas starts at (56, 52).
- Every kind, state, tool and action has an outline icon.
- An open session shows Fork and Stop in its header and *Allow once* /
  *Always for …* / *Deny with a reason* on a request. Inline code sits on a
  patch.
- Slots are labelled like *slot 2 · microVM 10.233.2.2 · 4 vCPU*. An
  empty slot offers *Start a session in slot N*.
- `--demo target` renders the target morning, and `--drawer lenses|history`
  opens a drawer in a screenshot.
- The graph is read in windows that fit one RPC frame, so large graphs
  load.

## 0.6.0

M5 of the "chat inside the graph" design (#26, #29): branching
conversations, on vpilot 0.7.

- Under every prompt in an open chat: fork · retry · edit. A live session
  also offers Fork in the inspector. They are vpilot's `fork`, `retry` and
  `edit`, the turn named by its prompt's transcript uuid. Edit sends the
  composer's text instead (refused while the composer is empty).
- A branch (`forked_from` a turn or session, `resumed_from` a session) sits
  beside the session it came from, right of its chips, at its height.
  `retries` and `edits` join the redone turn's session; a `forked_from`
  curve is left out where one of those joins the same cards.
- The scripted vpilot forks, retries and edits like vpilot 0.7, and the demo
  fleet has a fork.

## 0.5.0

M4 of the "chat inside the graph" design (#18): getting around.

- Back and forward (◀ ▶ in the header) walk the places you went;
  breadcrumbs run from the host down to the selection.
- ⌘K (or Ctrl+K) opens the jump palette. It searches every session,
  message, turn, thought and tool result, and Enter flies to the first hit.
  `--search TEXT` opens it in a screenshot.
- Saved lenses are Datalog rules (`Name = show(X) :- kind(X, "Agent").`),
  kept in `~/.config/atlas/lenses`. Type one in the left pane and Save it.
- Shift-click marks nodes. A marked set offers batch Allow, Deny, Stop and
  Send. `--mark ID` marks one in a screenshot.
- The minimap: click it to centre the camera there.
- A desktop notification when something newly needs you.
- Typed text is drawn (#24). Text inputs ask for `sans-serif`, which our font
  collection (no system fonts) did not map, so typed prompts, the palette's
  query and the lens draft were invisible. The generic families are now
  Atlas Sans and Atlas Mono. Tests type into the window's document through
  Blitz's own events.

## 0.4.0

M3 of the "chat inside the graph" design (#11), on vpilot 0.6.2.

- An open session shows its whole chat inside its card, drawn by Vello
  (decision 0001): markdown (paragraphs, headings, bullets, fenced code),
  code in JetBrains Mono with Copy, folded thinking, tool rows linked to
  the files they touched, the turn's reply, queued prompts (dashed) and the
  text being written (vpilot's `watch` partials, the whole message so far).
- A permission request is answered inline: Allow once, Always allow, Deny.
  Text typed in the composer before Deny is sent as the reason (vpilot 0.6:
  Claude is told why and the turn goes on).
- The composer is the DOM, laid over the card: Enter sends (vpilot queues it
  while a turn runs), Esc interrupts, `/` suggests commands, `@` suggests
  graph nodes, and a chip dragged onto it is mentioned.
- The context and cost meter, the model and effort chip, and the permission
  mode when it is not the default.
- Long texts come from vpilot's `/blobs/HEX`; a live session keeps its
  whole chat, finished turns and its subagents' own work included.
- Chips sit beside their session, in its container, so edges do not cross
  cards. `--open` takes vpilot's session id; the header says *open* when
  the selected session is opened.
- The window renders on the CPU by default, as in 0.3.1 (`--gpu` for wgpu).

## 0.3.1

- The window renders on the CPU by default (#19). Atlas 0.3.0's window froze
  an amdgpu/radv desktop: Vello's GPU compute timed out the gfx ring, the
  device was lost, and wgpu crashed inside Blitz's window renderer. Now
  Blitz's shell and the canvas are one vello_cpu scene shown through a
  softbuffer surface, and no GPU device is created. `atlas --gpu` keeps the
  wgpu window, for machines where it is known to work.
- Screenshots go through the same CPU renderer as the window.

## 0.3.0

M2 of the "chat inside the graph" design (#10).

- Containment layout instead of forces: a host is a region, its slots are
  dashed containers, a session is a card in its slot with what it spawned
  under it, and the branches, files and repositories it touched are chips
  beside it. PRs, issues and tasks go in "elsewhere". A session's turns,
  tool calls, messages and permission requests are drawn inside its card.
- Semantic zoom with five levels: fleet (dots), hosts (pills), glance
  (cards), open (a session opened in place shows its chat) and deep (tool
  output and diffs). Zooming changes the detail, never which nodes are
  there. Only what is on screen is drawn.
- Everything (no filter) is the default lens. A click on the selected
  session opens it; the inspector has Open chat / Close chat; the header
  shows the zoom and its level.
- vpilot 0.5's transcript kinds: a running turn's messages, thinking and
  usage, queued prompts and todos are a session's content. Files, commits
  and pull requests are chips. Tool results, commands and URLs stay with
  their tool call.
- `--screenshot` picks its source the way the window does (the graph, then
  vpilot's socket, then the demo), and names vpilot's socket as its
  commands. `--open ID` and `--zoom Z` frame a screenshot.
- The demo fleet is the mockups' afternoon on drakkar, muninn and mimir.
- Headless screenshots paint one at a time: blitz-paint 0.2 keeps its layer
  counts in process-wide statics, and two paints at once underflowed them.


## 0.2.0

- The graph source: id_effect_graph's Graph service (as vpilot v0.4 serves
  it), watched live with resume and rewound with the graph's own `as_of`;
  the default when `$XDG_RUNTIME_DIR/vpilot/graph.token` exists, else
  vpilot's socket, else the demo. `--graph ENDPOINT`, `--graph-token FILE`.
  Actions on graph nodes go to vpilot through the session they belong to.
- The graph mapping follows vpilot v0.4's graph contract: Host, Slot,
  Repository, Branch, Session (as Agent, state from its open edges), Turn,
  ToolCall, PermissionRequest; ended sessions, answered requests and finished
  turns leave the live view and stay in the timeline. The token file is read
  again at every reconnect.
- Releases are GitHub-only while id_effect_graph is a git dependency (until
  id_effect 0.14 is on crates.io): no .crate, no crates.io publish.

## 0.1.0

The first release: roadmap v0.1 "See", v0.2 "Rewind" and v0.3 "Steer", on
vpilot or a scripted demo.

- A native window (Dioxus Native, no webview): lenses on the left ("Waiting
  on me", "Fleet", "By ticket", "Everything") with counts by kind, the graph
  canvas in the centre, an inspector on the right, a timeline scrubber at the
  bottom, a status line.
- The canvas is our own Vello scene behind Blitz's custom paint hook: nodes as
  labelled shapes coloured by kind, labelled edges with arrows, a glow on what
  waits for you, a stable incremental layout (a new node never moves the ones
  already placed), pan (drag), zoom (buttons), Fit, click to select, expand a
  node's neighbours.
- The timeline rewinds the graph to any instant (`as_of`) and holds it while
  live facts keep arriving; Live returns.
- The inspector shows a node's properties and edges and its actions: Allow
  once / Deny a permission request, Send prompt / Stop a session, Start a
  session in an idle slot.
- Two capabilities, `AtlasSource` (subscribe to a lens, `as_of`) and
  `AtlasCommands` (send_prompt, answer_permission, stop, start).
- vpilot (Industrial/id_vpilot v0.3) as both: its sessions become the graph
  (the host, each session and its state, worktree and slot, a waiting
  permission request; polled once a second, kept in Atlas's own log so the
  timeline rewinds them), and the inspector's actions are its `send`,
  `answer`, `stop` and `start`. The default when its socket exists;
  `--vpilot SOCKET` names another.
- The scripted demo (`--demo`): two hosts, four slots and three agents with a
  live script, and a scripted vpilot. `--graph` (id_effect_graph) refuses
  until that is released.
- `atlas --screenshot FILE` renders the app without a window or a GPU
  (vello_cpu) to a PNG, of the demo or (with `--vpilot`) of vpilot now; tests
  do the same for both and check the pictures.
- Edge labels sit beside their line, clear of nodes and node labels, or are
  left out (waits_for keeps its age always).
- The flake has `packages.<system>.default` (wrapped with the libraries winit
  and wgpu load), `overlays.default` (`pkgs.id_vatlas`) and `checks.package`.
