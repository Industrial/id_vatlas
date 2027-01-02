# 0004: the Timeline, a third view

Status: accepted (2027-01-02). Built in milestones M0–M9 of the plan
"Loom: supervise agents through time, cause and attention", approved by the
owner; the view is named **Timeline**.

## Decision

vatlas gets a third view beside Graph and Columns: **time across, one lane
per session under its host**. Graph answers *what is connected*; Columns
answers *what is in what*. Neither answers *what happened when, why it
started, and what waiting on me cost*. The Timeline does, on the same graph
and log, with no new store.

It is not "chat sessions with a sidebar". What it shows that no other view
does:

| | What | Where |
|---|---|---|
| Threads | a lane per session: its state's colour, a bead for how it ended (✓ ✕ ⏸ …), its turns, tool calls and requests as knots culled by the zoom | `timeline::threads`, `knots` |
| You | the person's own row: each wait tied to the thread it held up, what still waits queued at the now edge by what its delay costs | `waits`, `queue` |
| Attention debt | each open wait's minutes times its cost; the meter (`attn`) that leads *N needs you*, in the bell's place, fills with it | `debt`, `debt_level` |
| Provenance rails | threads of one cause (an equilibrium pull request's attempts) under one rail; its card says the cause, the purpose and each attempt | `provenance_of`, vpilot's `provenance` op |
| Collisions | a red cross where two live sessions touched one file or branch | `collisions` over `layout::uses` |
| The tide | what the fleet spent, as bars along the axis, the budget's line over them; the status bar's burn and today's spend | `spent`, `tide`, `budget`, `today` |
| Replay | the now edge's handle dragged back rewinds every view (History's existing `as_of`); Live comes back | `egui_timeline::replay` |
| Marks and the diff | two clicks on the axis: what started, ended, was spent and merged between them | `diff_of` |

## What it reads

- **The graph and the log**, as the other views do. Rewound, the log up to
  the time (`log_at`) and the graph as History rebuilds it.
- **vpilot's provenance** (id_vpilot ≥ the release with `Fact::Provenance`):
  `origin`, `cause`, `purpose` on a session, set by `vpilot run --origin
  --cause --purpose` and by equilibrium (`{cause}`, `{purpose}` in its
  command template). A session without them falls back to its fix
  directory's name (`OWNER--NAME--fix-N-…` → the pull request).
- **Usage and Budget nodes** for the tide; without them there is no tide and
  no `status-spend`.

## Constraints kept

- Voltaic and id_effect: the model in `src/timeline.vlt` is pure functions
  of the graph, the log and `Tl`; `src/egui_timeline.vlt` draws and sends
  transitions through the hub. No threads, loops or timers of its own.
- egui on glow only (docs/decisions/0003-egui.md); nothing here uses the GPU
  beyond egui's painter.
- Every way in is in the interaction model (`spec/model.vlt`: `timeline.*`,
  `key.view`) and covered by scenarios (`spec/features/timeline.vlt`,
  `views/switch/timeline-key`); ids are in `spec/ids.md`.

## Rejected

- **A Gantt chart per host.** Loses the person's row and the causes; the
  lanes are per session because a session is what waits on you.
- **A separate spend store.** Usage already arrives as graph nodes; a second
  store would drift.
- **Replay of its own.** History already rewinds every view; the Timeline's
  now edge drives it, so the views can never disagree about the time.
