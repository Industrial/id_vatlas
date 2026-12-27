# Changelog

## 0.1.0

The first release: roadmap v0.1 "See", v0.2 "Rewind" and v0.3 "Steer", on a
scripted backend.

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
  `AtlasCommands` (send_prompt, answer_permission, stop, start), each with a
  scripted implementation: a demo fleet of two hosts, four slots and three
  agents with a live script. The id_effect_graph source and the vpilot client
  follow when those APIs are released (`--graph`, `--vpilot` say so).
- `atlas --screenshot FILE` renders the app without a window or a GPU
  (vello_cpu) to a PNG; a test does the same and checks the picture.
- The flake has `packages.<system>.default` (wrapped with the libraries winit
  and wgpu load), `overlays.default` (`pkgs.id_vatlas`) and `checks.package`.
