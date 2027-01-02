# id_vatlas

**Atlas**: a native desktop graph browser for everything your coding agents
do. Hosts, slots, agent sessions, permission requests, pull requests, tasks,
issues, repositories and worktrees are nodes; what connects them are edges;
every fact has a time. Atlas shows the part you ask for (a lens), lets you
rewind it, and lets you answer what is waiting for you.

![Atlas: drakkar, muninn, mimir offline and github; one session opened in place, waiting on you to allow a git push](docs/atlas.png)

- **Top bar**: ◀ ▶ (Alt+← →) walk back and forward through where you were;
  the breadcrumbs (lens › host › slot › session) fly up; the search box (⌘K /
  Ctrl+K) jumps to any node or message by its words; *N needs you* flies to
  the oldest request waiting on you and opens it; zoom `−` `+` and *Fit*;
  *History* (`H`). The keys work with nothing focused (a click on the graph
  is enough); in the composer they are text. Esc closes the topmost thing
  first: the palette, a drawer, then it interrupts a running turn, then it
  closes the open card.
- **Rail** (left, 56 px): one outline icon per lens, the *Waiting on me*
  count on its icon. `[` (or the top icon) opens the lens drawer over the
  graph, never moving it: *Everything* (no filter, the default), *Waiting on
  me*, *Running now*, *Changed today*, *By repository*, *By ticket* (`1`–`6`),
  saved lenses, and the kinds with their counts. Pin it to keep it open; Esc
  or a click on the graph closes it.
- **Canvas**: containment, not forces. A host is a region (what it is, its
  slots, online or why not), its slots dashed containers (*slot 2 · microVM
  10.233.2.2 · 4 vCPU*; an empty one offers *Start a session*), a session a
  card in its slot with its state as icon and words, the branches and files
  it touched chips beside it; PRs and issues sit under their forge. Space+drag
  pans, the wheel (or a pinch, or Ctrl+wheel) zooms about the pointer, and
  over an open chat that is longer than its card the wheel scrolls it;
  double-click opens in place. The zoom changes the
  detail, never which nodes are there: *fleet* (state icons), *hosts*
  (pills), *glance* (cards), *open* (the chat in place) and *deep* (tool
  output and diffs). An open session answers right there: Fork and Stop in
  its header, *Allow once* / *Always for …* / *Deny with a reason* on a
  request, the composer under its thread (each open card its own, a draft
  per session), and a
  folded *Details* row at the end of the thread with the rest of its
  properties. Fork, retry and edit show beside a prompt while the pointer is
  over it; a fork, retry or edit sits beside its session, its curve ending
  at the turn it came from. There is no inspector column: a selected thing's details are a
  popover by it.
- **Needs you**: only a pending permission or a question counts. A session
  that finished its turn and waits for your next prompt says *waiting*, but
  is not counted.
- **Motion**: drawers slide in 160 ms, the camera flies 220 ms to what you
  open, go back to or fit, and the minimap's dot pulses once on a new
  event. A screenshot has no motion: it shows where everything ends.
- **Saved lenses**: Datalog over the graph's facts (`kind(N, K)`,
  `prop(N, P, V)`, `edge(A, P, B)`); a lens shows its `show(X)`. One per line
  of `$XDG_CONFIG_HOME/vatlas/lenses` (or `~/.config/vatlas/lenses`), or typed
  into the drawer as `Name = rules` and saved there; `--lens NAME` opens with
  one:

  ```
  Sessions and their files = show(S) :- kind(S, "Agent"). show(F) :- kind(F, "File").
  ```
- **History** (`H`, a drawer from the bottom): a lane per host and one for
  github over 1 h, 6 h, today or 7 d: when sessions ran, and what happened
  (a session, a branch, a PR, checks, a request for you). Click to see the
  graph as it was then; nothing moves, *Back to live* returns.
- **Views** (the switch left of the search; `v` the next, `V` the one before):
  *Graph* (the canvas), *Columns* (Hosts › Sessions › Repositories ›
  Branches › Files) and *Timeline*: time across, a lane per session under
  its host, how each ended, and your own row, each wait tied to the thread it
  held up. Threads of one cause (an equilibrium pull request's attempts,
  from vpilot's `--origin` / `--cause` / `--purpose`) run under one rail; a
  red cross marks two live sessions on one file or branch; the tide along
  the axis is what the fleet spent, against its budget. Drag the now edge
  back and every view rewinds; click the axis twice for what started,
  ended, was spent and merged between the marks
  ([docs/decisions/0004-timeline.md](docs/decisions/0004-timeline.md)).
  *N needs you* leads with the attention meter, four bars that fill with
  how long your waits have waited times what each delay costs.
- **Status bar**: live or *as of*, the hosts and which are offline or
  reconnecting (both drawn the target's offline way), what the fleet burns
  and spent today, the hints; an error replaces the hints in red for 6 s,
  then goes to History's log.

No webview and no JavaScript: the window is [egui](https://github.com/emilk/egui)
on OpenGL (glow), and the canvas is our own display list painted into it
([docs/decisions/0003-egui.md](docs/decisions/0003-egui.md)). Written in
[Voltaic](https://github.com/Industrial/voltaic) on
[id_effect](https://github.com/Industrial/id_effect), the window included.
The Dioxus Native shell it replaced was removed after v0.16; that tag is
the way back.

## Screenshots

Rendered headlessly by `vatlas --screenshot`, from the real program. Since 0.9
Atlas is 1:1 with the target design: the three boards of the demo morning
(`vatlas --screenshot --demo target --size 1440x900 [--drawer lenses|history]`)
are compared pixel by pixel with the pictures in
[`docs/mockups/target/`](docs/mockups/target/). In each pair the target is on
the left and Atlas on the right; the heat map marks what still differs.

| board | pixels that differ (ΔE00 > 5) | mean ΔE00 | SSIM |
|---|---|---|---|
| main (`Target.png`) | 0.31 % | 0.67 | 0.9640 |
| lenses (`Target-Lenses.png`) | 0.27 % | 0.56 | 0.9709 |
| history (`Target-History.png`) | 0.43 % | 0.67 | 0.9658 |

What is left is either on purpose or out of reach, and each item is listed in
[`docs/design/target-remaining.md`](docs/design/target-remaining.md): the
folded *Details* row (the spec asks for it, the picture predates it), History
rewound to the request's real time (so the status bar says *As of*), counts
computed from the demo graph where the picture's are illustrative, the
minimap's true viewport, the missing tabular digits, and 1 px glyph
anti-aliasing.

![Target (left) and Atlas 0.9 (right): the main board](docs/screenshots/vs-target-main.png)

<details>
<summary>The heat maps, and the lens and History boards</summary>

![Where the main board still differs from the target](docs/screenshots/vs-target-main-heat.png)

![Target (left) and Atlas 0.9 (right): the lens drawer](docs/screenshots/vs-target-lenses.png)

![Where the lens board still differs from the target](docs/screenshots/vs-target-lenses-heat.png)

![Target (left) and Atlas 0.9 (right): History, rewound to the push request](docs/screenshots/vs-target-history.png)

![Where the History board still differs from the target](docs/screenshots/vs-target-history-heat.png)

</details>

| | |
|---|---|
| ![The lens drawer over the graph: lenses with counts, saved lenses, kinds](docs/screenshots/target-lenses.png) | ![The History drawer: a lane per host and github, rewound to the request for you](docs/screenshots/target-history.png) |
| `[`: the lens drawer, over the graph (0.9) | `H`: History, a lane per host, rewound to the push request (0.9) |
| ![Waiting on me: the session that needs you and its PR](docs/screenshots/target-waiting.png) | ![Deep distance: the session's diffs and test output](docs/screenshots/target-deep.png) |
| *Waiting on me* (0.9.2) | *deep* (200%): diffs and tool output (0.9.2) |
| ![Hosts distance: session pills in their slots](docs/screenshots/target-hosts.png) | ![Fleet distance: a session is its state icon](docs/screenshots/target-fleet.png) |
| *hosts* (40%) (0.9.2) | *fleet* (15%) (0.9.2) |

Earlier releases:

| | |
|---|---|
| ![Everything on the demo fleet: three hosts, their slots, sessions and what they touched](docs/screenshots/zoom-everything-fit.png) | ![Session s2 opened in place: its chat, tool calls and the pending git push](docs/screenshots/zoom-open.png) |
| *Everything*, no filter: hosts, slots, sessions, artifacts (0.3) | A session opened in place: its chat (0.3) |
| ![A vpilot 0.5.1 session opened: its markdown reply with a python block and Copy, a Bash row, the turn's late reply, the context meter](docs/screenshots/chat-live.png) | ![A vpilot 0.5.1 session waiting on a Bash permission with a prompt queued behind it](docs/screenshots/chat-live-waiting.png) |
| The chat in the node, from vpilot 0.5.1's graph: markdown, code in JetBrains Mono with Copy, tool rows, the meter (0.4) | A request inline (Allow once · Always allow · Deny) and a queued prompt (0.4) |
| ![The jump palette over a real vpilot 0.5.1 VM session: every message, turn and tool result matching "version"](docs/screenshots/jump-live.png) | ![Three nodes marked, the batch commands they offer, breadcrumbs and the minimap](docs/screenshots/marked.png) |
| ⌘K jump over every message, from drakkar's live graph; breadcrumbs and ◀ ▶ in the header (0.5) | A marked set (shift-click): batch Allow · Deny · Stop · Send; the minimap (0.5) |
| ![Three haiku branches of one session on vpilot 0.7: a fork, a retry and an edit beside it](docs/screenshots/fork.png) | ![The session opened: fork, retry and edit under each prompt, Fork in the inspector](docs/screenshots/branch-row.png) |
| A fork, a retry and an edit of one real session (vpilot 0.7), beside it: `forked_from`, `retries`, `edits` (0.6) | Under every prompt: fork, retry, edit (the composer's text sent instead) (0.6) |
| ![A saved Datalog lens: sessions and their files](docs/screenshots/lens-saved.png) | ![A finished VM session on drakkar opened by its vpilot id](docs/screenshots/vm-session-live.png) |
| A saved lens (Datalog, `~/.config/vatlas/lenses`) (0.5) | `--open v…` with a vpilot session id: a finished VM turn's messages (0.4) |
| ![Fleet distance: a session is a dot](docs/screenshots/zoom-fleet.png) | ![Host distance: slots and session pills](docs/screenshots/zoom-hosts.png) |
| Semantic zoom, *fleet* (12%) | *hosts* (40%) |
| ![Glance distance: session cards](docs/screenshots/zoom-glance.png) | ![Deep distance: tool output and diffs](docs/screenshots/zoom-deep.png) |
| *glance* (100%) | *deep* (200%): tool output and diffs |
| ![The live graph from vpilot 0.4 on one host](docs/screenshots/graph-live-everything.png) | ![vpilot's sessions, one waiting on a permission](docs/screenshots/vpilot-waiting.png) |
| *Everything*, from vpilot's live graph on drakkar | *Waiting on me*, from vpilot's socket |
| ![The Fleet lens on vpilot's sessions](docs/screenshots/vpilot-fleet.png) | ![The By ticket lens on the demo fleet](docs/screenshots/demo-ticket.png) |
| *Fleet*, from vpilot | *By ticket*, on the demo fleet |

## Where it is going: the chat inside the graph

The approved design for the next releases. The graph is the product; a
session's conversation is what its node becomes when you zoom in. With no
filter, Atlas shows everything running on every host; zooming changes how much
each node shows, never which nodes are there. These are mockups, not
screenshots: the sources are in [`docs/mockups/`](docs/mockups/) (`.dc.html`).

![Mockup: everything on three hosts, one session opened in place as a chat with an inline permission](docs/mockups/mockup-main.png)

![Mockup: semantic zoom, one session at fleet, host, glance, open and deep distances](docs/mockups/mockup-zoom.png)

<details>
<summary>The plan: every chat feature, where it lives in the graph, and the milestones</summary>

![The plan: principles, feature map and milestones M1 to M6](docs/mockups/mockup-plan.png)

</details>

| Milestone | What | Where |
|---|---|---|
| M1 | The whole transcript in the graph: messages, thinking, tool calls with input and output, subagents, todos, usage | id_vpilot 0.5 |
| M2 | Semantic zoom (five levels) and containment layout: host, slot, session, what it spawned (done, see Screenshots) | id_vatlas 0.3 |
| M3 | The chat in the node: thread, tool rows, diffs, inline permissions, composer with `/` and `@`, interrupt, queue, streaming (done, see Screenshots and [decision 0001](docs/decisions/0001-chat-rendering.md)) | id_vatlas 0.4, id_vpilot 0.5 |
| M4 | Getting around: back and forward, breadcrumbs, ⌘K, saved lenses, selection sets, minimap, notifications (done, see Screenshots) | id_vatlas 0.5 |
| M5 | Branching conversations: fork, edit and retry as graph branches (done, see Screenshots) | id_vatlas 0.6, id_vpilot 0.7 |
| M6 | The whole fleet over the mesh: one Atlas sees and steers every host (done, see [The fleet over the mesh](#the-fleet-over-the-mesh)) | id_vatlas 0.8 |
| M7 | The target UI ([spec](docs/design/target-ui.md), [pictures](docs/mockups/target/)): a 56 px icon rail with the lens drawer, History as a drawer, no inspector, an outline icon for every kind, state and action, Inter and JetBrains Mono (done, see Screenshots); 1:1 with the pictures, with motion, keys and needs-you as designed (done) | id_vatlas 0.7, 0.9 |

## Backends

Atlas talks to two capabilities:

| Capability | Implementations, in the order Atlas picks them |
|---|---|
| `AtlasSource`: subscribe to a lens, the graph `as_of` an instant | with remotes, the fleet: this host's source and each remote's vpilot 0.8 over the mesh (`Pilot.watch`), merged; else id_effect_graph's Graph service as [id_vpilot](https://github.com/Industrial/id_vpilot) v0.4 serves it (`ws://127.0.0.1:7817/rpc/ws`, when `$XDG_RUNTIME_DIR/vpilot/graph.token` exists; watched live with resume, rewound by the graph's own `as_of`; `--graph ENDPOINT`, `--graph-token FILE`); vpilot's local API (`list` polled once a second); the scripted demo fleet (`--demo`) |
| `AtlasCommands`: send a prompt, answer a permission, stop, start, fork, retry, edit | in the fleet, routed to the daemon that owns the node (a remote one through `Pilot.act`, signed); vpilot's `send`, `answer`, `stop`, `start`, `fork`, `retry`, `edit` (graph nodes are addressed through their vpilot session); or the scripted vpilot of the demo |

## Run

```sh
nix run github:Industrial/id_vatlas            # vpilot's graph, else its sessions, else the demo
nix run github:Industrial/id_vatlas -- --demo  # the demo fleet (one source)
vatlas --remote muninn=100.64.0.7:7818          # and another host's vpilot, over the mesh
vatlas --screenshot now.png --vpilot $XDG_RUNTIME_DIR/vpilot/api.sock
vatlas --screenshot atlas.png --lens fleet      # a PNG, no window, no GPU
vatlas --demo --screenshot s2.png --open agent:s2 --zoom 1   # a session's chat
vatlas --demo target --screenshot t.png --size 1440x900 --drawer history  # the target morning, History open
vatlas --test-driver --demo evening             # JSON commands on stdin, no window (spec/ids.md)
vatlas --help
```

Atlas depends on id_effect_graph as a git dependency until id_effect 0.14 is
on crates.io, so releases from v0.2.0 are GitHub-only (the binary, an SBOM);
`cargo install id_vatlas` stays at 0.1.0 until then.

The window is eframe's on glow (OpenGL), never wgpu: Vello's GPU compute
hung an amdgpu/radv desktop (Mesa 26.3, a gfx ring timeout and a lost
device), and plain OpenGL has not. A screenshot and the test driver draw on
the CPU, with no window and no GPU. On NixOS the GPU driver comes from
`/run/opengl-driver`; the package's wrapper adds the libraries winit and
glow load (Wayland, xkbcommon, GL, X11).

To try the window without touching a desktop's GPU, run it inside a
headless Weston with its CPU renderer:

```sh
mkdir -m 700 -p /tmp/atlas-smoke
XDG_RUNTIME_DIR=/tmp/atlas-smoke nix run nixpkgs#weston -- --backend=headless \
  --renderer=pixman --socket=atlas --width=1400 --height=900 --idle-time=0 --debug &
XDG_RUNTIME_DIR=/tmp/atlas-smoke WAYLAND_DISPLAY=atlas DISPLAY= vatlas --demo &
(cd /tmp && XDG_RUNTIME_DIR=/tmp/atlas-smoke WAYLAND_DISPLAY=atlas nix shell nixpkgs#weston -c weston-screenshooter)
```

## The fleet over the mesh

vpilot 0.8 serves its API and graph to other hosts over id_effect's mesh
(`vpilot daemon --mesh-listen IP:7818`). Atlas shows those hosts beside its
own, one host region each:

```sh
vatlas --remote muninn=100.64.0.7:7818 --remote mimir   # mimir: port 7818
vatlas --remote muninn=100.64.0.7 --mesh-dir DIR --key FILE
vatlas --demo fleet                                     # two hosts, scripted
```

The remotes can also live in a fleet file, `$XDG_CONFIG_HOME/vatlas/fleet`
(or `--fleet FILE`), one setting per line. Before 0.10.0 the program was
called `atlas`: while `~/.config/vatlas/` has no `fleet` (or `lenses`), the
one in `~/.config/atlas/` is read (and lenses are added to it).

```
# hosts Atlas shows beside this one
remote muninn 100.64.0.7:7818
remote mimir mimir
mesh-dir /home/me/.local/state/vpilot/mesh
key /home/me/keys/operator
```

An option overrides the file. A `--remote` with the same name as a file
entry replaces it.

- **The mesh directory** is vpilot's by default (`STATE/vpilot/mesh`). Atlas
  dials as that node: its certificate, its pinned `peers`, its `cookie`.
  Each remote must pin this node's fingerprint (`vpilot mesh-id`), and this
  node must pin theirs.
- **Live updates.** Each remote is read once (`Pilot.query`, in windows),
  then followed with `Pilot.watch`, resumed after the last cursor. A hello
  every 5 s notices a host that stopped answering. A lost connection is
  dialled again every 2 s.
- **Link state.** A host region says *online*, *reconnecting* (it was
  reached before), or *offline* (never reached, or three tries failed), in
  the target UI's offline style. The status bar has an entry per host. A
  host that was never reached is shown as a stand-in region that says why.
- **Actions** go to the daemon that owns the node. A remote session gets an
  operator's act (`Pilot.act`), signed with `--key` (vpilot's default key,
  `id_ed25519` in your ssh directory, or an ssh-agent key). A refusal reads
  as the daemon's words in the status bar, e.g. *Stop on work · 2 refused:
  muninn: the signature is not by an operator's key*.
- **`--act`.** `vatlas --act ACTION --on ID [--text T]` runs the same path
  without a window and prints what the status line would say. ID is a node
  id, vpilot's session id, or its `HOST/ID`.

  ```sh
  vatlas --remote muninn=100.64.0.7 --act send --on muninn/v1798…-1 --text "hello"
  ```

Ids are writer-scoped in vpilot's graph, so the hosts' graphs merge without
clashes. If an id ever does clash, the first host to assert it keeps it.

## NixOS

```nix
{
  inputs.id_vatlas = {
    url = "github:Industrial/id_vatlas/v0.3.0";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Then `id_vatlas.packages.${system}.default`, or `overlays.default`
(`pkgs.id_vatlas`).

## Cargo

```sh
cargo install id_vatlas
vatlas
```

## Development

[devenv](https://devenv.sh): `devenv shell`, then `check` (fmt, clippy,
tests, packaging) and `check-nix` (the flake's checks). `devenv test` runs
both, as CI does. See [AGENTS.md](AGENTS.md).

`vatlas --test-driver` is for tests: it reads JSON commands on stdin (`dump`,
`click`, `key`, `type`, `wheel`, `drag`, `advance`, `snapshot`) and answers each
on stdout, with no window, on a clock that moves only on `advance`. With
`--window` it drives the real window instead, for Xvfb and xdotool. Ids,
selectors and answers: [spec/ids.md](spec/ids.md). `e2e/driver-smoke.sh` opens
a session, allows its request and stops it that way; `e2e/vpilot-smoke.sh`
does the same against a throwaway vpilot.

The behaviour is specified as a BDD tree on [id_vbdd](https://github.com/Industrial/id_vbdd):
the interaction model ([spec/model.vlt](spec/model.vlt), every way into the app, checked
against the source by its lint), scenarios per area ([spec/features/](spec/features/)), change
files ([changes/](changes/)), and a Driver ([spec/driver.vlt](spec/driver.vlt)) that runs
`vatlas --test-driver` on the demos or on a throwaway vpilot daemon with a stand-in claude.
`devenv shell -- bdd` runs it and prints the model's coverage.

The Inter font (`assets/InterVariable.ttf`, SIL Open Font License,
`assets/OFL.txt`) is embedded, so the picture is the same on every machine.

## License

MIT
