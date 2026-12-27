# id_vatlas

**Atlas**: a native desktop graph browser for everything your coding agents
do. Hosts, slots, agent sessions, permission requests, pull requests, tasks,
issues, repositories and worktrees are nodes; what connects them are edges;
every fact has a time. Atlas shows the part you ask for (a lens), lets you
rewind it, and lets you answer what is waiting for you.

![Atlas: everything on three hosts, a session waiting on you](docs/atlas.png)

- **Lenses** (left): *Everything* (no filter, the default), *Waiting on me*
  (permission requests and agents waiting for you, two hops around them),
  *Fleet* (hosts, slots, agents), *By ticket* (issues and pull requests with
  what works on them).
- **Canvas** (centre): containment, not forces. A host is a region, its slots
  dashed containers, a session a card in its slot (what it spawned under it),
  the branches and files it touched chips beside it; PRs and issues go in
  *elsewhere*. Drag to pan, `−` `+` to zoom, *Fit*. The zoom changes the
  detail, never which nodes are there: *fleet* (dots), *hosts* (pills),
  *glance* (cards), *open* (click a selected session again: its chat in
  place) and *deep* (tool output and diffs).
- **Inspector** (right): the selected node's properties and edges, and its
  actions: *Allow once* / *Deny* a permission request, *Send prompt* / *Stop*
  a session, *Start session* in an idle slot, *Expand neighbours*.
- **Getting around**: ◀ ▶ (Alt+← →) walk back and forward through where you
  were; the breadcrumbs (host › slot › session) fly up; ⌘K / Ctrl+K jumps to
  any node or message by its words, its session opened; shift-click marks
  nodes and the right pane sends, answers or stops them together; the minimap
  (bottom right) moves the camera; a desktop notification for anything that
  newly needs you flies there when clicked.
- **Saved lenses**: Datalog over the graph's facts (`kind(N, K)`,
  `prop(N, P, V)`, `edge(A, P, B)`); a lens shows its `show(X)`. One per line
  of `$XDG_CONFIG_HOME/atlas/lenses` (or `~/.config/atlas/lenses`), or typed
  into the box under the lenses as `Name = rules` and saved there; `--lens
  NAME` opens with one:

  ```
  Sessions and their files = show(S) :- kind(S, "Agent"). show(F) :- kind(F, "File").
  ```
- **Timeline** (bottom): click anywhere on it to see the graph as it was then;
  live facts keep arriving underneath, *Live* returns.

No webview and no JavaScript: the shell is [Dioxus
Native](https://github.com/DioxusLabs/blitz) (Blitz), and the canvas is our
own [Vello](https://github.com/linebender/vello) scene painted where Blitz's custom
paint hook puts the canvas. Written in
[Voltaic](https://github.com/Industrial/voltaic) on
[id_effect](https://github.com/Industrial/id_effect).

## Screenshots

Rendered headlessly by `atlas --screenshot`, from the real program.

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
| A saved lens (Datalog, `~/.config/atlas/lenses`) (0.5) | `--open v…` with a vpilot session id: a finished VM turn's messages (0.4) |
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
| M6 | The whole fleet over the mesh: one Atlas sees and steers every host | fleet epic |

## Backends

Atlas talks to two capabilities:

| Capability | Implementations, in the order Atlas picks them |
|---|---|
| `AtlasSource`: subscribe to a lens, the graph `as_of` an instant | id_effect_graph's Graph service as [id_vpilot](https://github.com/Industrial/id_vpilot) v0.4 serves it (`ws://127.0.0.1:7817/rpc/ws`, when `$XDG_RUNTIME_DIR/vpilot/graph.token` exists; watched live with resume, rewound by the graph's own `as_of`; `--graph ENDPOINT`, `--graph-token FILE`); vpilot's local API (`list` polled once a second); the scripted demo fleet (`--demo`) |
| `AtlasCommands`: send a prompt, answer a permission, stop, start, fork, retry, edit | vpilot's `send`, `answer`, `stop`, `start`, `fork`, `retry`, `edit` (graph nodes are addressed through their vpilot session); or the scripted vpilot of the demo |

## Run

```sh
nix run github:Industrial/id_vatlas            # vpilot's graph, else its sessions, else the demo
nix run github:Industrial/id_vatlas -- --demo  # the demo fleet
atlas --screenshot now.png --vpilot $XDG_RUNTIME_DIR/vpilot/api.sock
atlas --screenshot atlas.png --lens fleet      # a PNG, no window, no GPU
atlas --demo --screenshot s2.png --open agent:s2 --zoom 1   # a session's chat
atlas --help
```

Atlas depends on id_effect_graph as a git dependency until id_effect 0.14 is
on crates.io, so releases from v0.2.0 are GitHub-only (the binary, an SBOM);
`cargo install id_vatlas` stays at 0.1.0 until then.

The window renders on the CPU by default: Blitz's shell and the canvas are
one vello_cpu scene shown through a softbuffer surface (Wayland shared
memory), so Atlas never creates a GPU device. Vello's GPU compute hung an
amdgpu/radv desktop (Mesa 26.3, a gfx ring timeout and a lost device), so the
wgpu window is opt-in: `atlas --gpu`, on machines where it is known to work.
On NixOS the GPU driver then comes from `/run/opengl-driver`; the package's
wrapper adds the libraries winit and wgpu load (Wayland, xkbcommon, Vulkan,
GL).

To try the window without touching a desktop's GPU, run it inside a
headless Weston with its CPU renderer:

```sh
mkdir -m 700 -p /tmp/atlas-smoke
XDG_RUNTIME_DIR=/tmp/atlas-smoke nix run nixpkgs#weston -- --backend=headless \
  --renderer=pixman --socket=atlas --width=1400 --height=900 --debug &
XDG_RUNTIME_DIR=/tmp/atlas-smoke WAYLAND_DISPLAY=atlas DISPLAY= atlas --demo &
(cd /tmp && XDG_RUNTIME_DIR=/tmp/atlas-smoke WAYLAND_DISPLAY=atlas nix shell nixpkgs#weston -c weston-screenshooter)
```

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
atlas
```

## Development

[devenv](https://devenv.sh): `devenv shell`, then `check` (fmt, clippy,
tests, packaging) and `check-nix` (the flake's checks). `devenv test` runs
both, as CI does. See [AGENTS.md](AGENTS.md).

The Inter font (`assets/InterVariable.ttf`, SIL Open Font License,
`assets/OFL.txt`) is embedded, so the picture is the same on every machine.

## License

MIT
