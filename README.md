# id_vatlas

**Atlas**: a native desktop graph browser for everything your coding agents
do. Hosts, slots, agent sessions, permission requests, pull requests, tasks,
issues, repositories and worktrees are nodes; what connects them are edges;
every fact has a time. Atlas shows the part you ask for (a lens), lets you
rewind it, and lets you answer what is waiting for you.

![Atlas: the "Waiting on me" lens with a permission request selected](docs/atlas.png)

- **Lenses** (left): *Waiting on me* (permission requests and agents waiting
  for you, two hops around them), *Fleet* (hosts, slots, agents), *By ticket*
  (issues and pull requests with what works on them), *Everything*.
- **Canvas** (centre): drag to pan, `−` `+` to zoom, *Fit*, click to select.
  The layout is incremental: new facts settle in beside their neighbours and
  nothing already placed moves.
- **Inspector** (right): the selected node's properties and edges, and its
  actions: *Allow once* / *Deny* a permission request, *Send prompt* / *Stop*
  a session, *Start session* in an idle slot, *Expand neighbours*.
- **Timeline** (bottom): click anywhere on it to see the graph as it was then;
  live facts keep arriving underneath, *Live* returns.

No webview and no JavaScript: the shell is [Dioxus
Native](https://github.com/DioxusLabs/blitz) (Blitz), and the canvas is our
own [Vello](https://github.com/linebender/vello) scene drawn into a texture
through Blitz's custom paint hook. Written in
[Voltaic](https://github.com/Industrial/voltaic) on
[id_effect](https://github.com/Industrial/id_effect).

## Backends

Atlas talks to two capabilities:

| Capability | Today | Next |
|---|---|---|
| `AtlasSource`: subscribe to a lens, the graph `as_of` an instant | [id_vpilot](https://github.com/Industrial/id_vpilot)'s sessions (its local API, `list` polled once a second): host, sessions, worktrees, slots, waiting permission requests; or the scripted demo fleet (`--demo`) | id_effect_graph's GraphService (ADR 0022), once released (`--graph`) |
| `AtlasCommands`: send a prompt, answer a permission, stop, start | vpilot's `send`, `answer`, `stop`, `start`; or the scripted vpilot of the demo | |

## Run

```sh
nix run github:Industrial/id_vatlas            # vpilot's sessions (when vpilot runs), else the demo
nix run github:Industrial/id_vatlas -- --demo  # the demo fleet
atlas --screenshot now.png --vpilot $XDG_RUNTIME_DIR/vpilot/api.sock
atlas --screenshot atlas.png --lens fleet      # a PNG, no window, no GPU
atlas --help
```

On NixOS the GPU driver comes from `/run/opengl-driver`; the package's
wrapper adds the libraries winit and wgpu load (Wayland, xkbcommon, Vulkan,
GL).

## NixOS

```nix
{
  inputs.id_vatlas = {
    url = "github:Industrial/id_vatlas/v0.1.0";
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
