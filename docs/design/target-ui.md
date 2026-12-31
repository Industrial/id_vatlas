# Atlas target UI

Status: chosen by the owner on 2026-12-27. Layout of direction A, colours of B/E,
lens sidebar collapsed by default, History hidden behind a button.

| Default | Lens sidebar open (`[`) | History open (`H`) |
|---|---|---|
| ![](../mockups/target/Target.png) | ![](../mockups/target/Target-Lenses.png) | ![](../mockups/target/Target-History.png) |

The pictures are the acceptance test. Their source is `docs/mockups/target/*.dc.html`
(plain HTML and CSS: every size and colour below can be read from it). The full
canvas, with the four directions not taken and the icon sheet:
https://claude.ai/artifact/QarnF4FvtxupKaok5TCfga

## 1. What it is

One window, four parts, nothing else on screen by default:

```
┌──────────────────────────── top bar 52 ─────────────────────────────┐
│ rail │                                                              │
│  56  │                      the graph (canvas)                      │
│      │                                                    minimap   │
├──────┴──────────────────────── status 30 ───────────────────────────┤
```

- **Top bar**: where you are, how to go elsewhere, what needs you.
- **Rail**: lenses as icons. Expands into a drawer over the graph.
- **Graph**: hosts → slots → sessions, and what sessions touched, all on one plane.
  An opened session is its whole chat, in place, at its spot in the graph.
- **Status bar**: live or not, which hosts are reachable, key hints.

Gone compared with Atlas 0.5/0.6: the 210 px lens column (now the rail and
drawer), the 320 px inspector column (its content moves into the cards, see §4.6), and
the timeline row (now the History drawer).

## 2. Look

### 2.1 Colour tokens (one table, used by `atlas.css` and the scene)

| Token | Hex | Use |
|---|---|---|
| `bg` | `#0E0F12` | window, canvas ground, composer field |
| `panel` | `#15171B` | top bar, rail, drawers, status bar, open card |
| `raised` | `#1C1E23` | cards, buttons, tool rows, tags |
| `line` | `#2A2D33` | borders, separators, region outlines |
| `line2` | `#363A42` | card borders, dashed slot outlines, stronger dividers |
| `fg` | `#EDEEF0` | primary text |
| `mute` | `#A3A7AF` | secondary text, idle icons |
| `faint` | `#757A84` | labels, hints, counts |
| `accent` | `#86AEFF` | selection, active lens, kind icons in places, Send, minimap view |
| `accentbg` | `#18233A` | active lens, your message bubble, pressed toggle |
| `amber` | `#FFA24D` | waiting on you, permission, the open card's ring |
| `amberbg` | `#2D1F12` | permission block, needs-you pill |
| `green` | `#6BD69B` | running, passed, online, `+` lines |
| `violet` | `#BBA6FF` | code things: branch, file, PR; hot edges |
| `red` | `#FF7F82` | stop, failed, denied, `−` lines, issues |

Canvas dot grid: 1 px dots `#1F2126` every 24 px. Edges: `#3A3E47` 1.3 px;
edges of the open session are `violet`. Regions are `rgba(21,23,27,.72)` over
the grid. Shadows only on things that float: the open card
(`0 0 0 4px rgba(255,162,77,.12), 0 24px 48px rgba(0,0,0,.35)`) and drawers.

### 2.2 Type (fonts already embedded: Inter as "Atlas Sans", JetBrains Mono as "Atlas Mono")

| Role | Face | Size / weight |
|---|---|---|
| Brand | Sans | 15 / 700 |
| Breadcrumb, buttons, body, chat | Sans | 13 / 400, current crumb 600; chat line-height 1.5 |
| Card title | Sans | 14 / 600 |
| Open card title | Sans | 14.5 / 600 |
| Card sub, tags, region subtitle | Sans | 12 / 400 `mute` |
| State line on cards | Sans | 11.5 / 600, state colour |
| Section labels (drawer) | Sans | 10.5 / 600, uppercase, tracking .09em, `faint` |
| Paths, branches, commands, counts | Mono | 12 (11.5 in results) |

Numbers that change (zoom %, counts, times) use tabular figures.

### 2.3 Icons

One outline icon per kind of thing, per state and per action. 24 px grid,
1.7 px round stroke, coloured by `currentColor`; drawn at 14 px in text rows,
16 px in buttons and the rail, 18 px in region headers. The full set and its path data are in
`docs/mockups/target/Target.dc.html` (`<symbol id="i-…">`) and on the icon
sheet. Mapping:

| Thing | Icon | Colour |
|---|---|---|
| Host desktop / laptop / server | `desktop` `laptop` `server` | `accent` |
| Elsewhere (GitHub) | `globe` | `accent` |
| Slot (microVM) | `slot` | `faint` on the dashed outline |
| Session / subagent / you | `agent` `subagent` `user` | `fg` |
| Thinking | `think` | `faint` |
| Read / Write / Edit / Bash / Grep·Glob / WebFetch / other·MCP / Task | `read` `write` `edit` `bash` `search` `fetch` `tool` `subagent` | `accent` |
| Branch / commit / file / PR / issue | `branch` `commit` `file` `pr` `issue` | `violet`, issue `red` |
| Running / waiting / permission / idle / done / failed / denied / offline | `running` `wait` `perm` `idle` `check` `failed` `deny` `offline` | green / amber / amber / mute / green / red / red / faint |
| Fork / retry / resume / stop / send / history / lens / saved / fit / minimap / sidebar | as named | `fg`, stop `red`, send on `accent` |

Rule: a kind is recognisable by shape alone; a state is shape and colour.
No icon-less dots or squares remain anywhere.

## 3. Layout, part by part (sizes in px at 1440×900)

### 3.1 Top bar (52, `panel`, bottom border `line`)
Left to right, 10 apart, 14 padding:
logo mark (22 square, `accentbg`, atlas icon) + "Atlas" ·
Back · Forward (30 square buttons) ·
breadcrumb `lens / host / slot / session`, each with its icon, `/` in `faint`, the
last crumb bold ·
(push right) search field 360×32 on `bg`, placeholder "Search or filter: kind:Session state:waiting", `⌘K` key cap ·
needs-you pill (amber on amberbg, bell icon, "1 needs you"; hidden at 0) ·
zoom group (− · 100% · + · Fit) ·
History button (icon + word; pressed look while open).

### 3.2 Rail (56 wide, `panel`, right border `line`)
Sidebar toggle (top) · separator · one 38 px button per lens: Everything,
Waiting on me (amber count badge), Running now, Changed today, By repository,
By ticket · separator · Saved lenses. Active lens: `accentbg` with `accent`
icon. Tooltip = lens name and count.

### 3.3 Lens drawer (256 wide, overlays the graph from the rail's edge, drop shadow)
Header "Lenses and kinds" with Pin and Close. Sections: lenses with counts
(the Waiting badge stays amber), Saved, "Kinds · all shown" with an icon and a
count per kind. Closed by default; `[` or the rail toggle opens it; Esc or a
click on the graph closes it unless pinned. Pinned is remembered across runs.
It never pushes or reflows the graph.

### 3.4 Graph
- **Host region**: rounded 14, header row = icon, bold name, subtitle
  ("desktop · 2 slots · gateway on your login"), right-aligned green "online".
  Offline host: dashed outline, no fill, `faint` text, the offline icon, one line why.
- **Slot**: dashed `line2` outline, label sitting on the top border ("slot 2 ·
  microVM 10.233.2.2 · 4 vCPU") on a `bg` patch. Empty slot: dashed box with
  "+ Start a session in slot N" (a button).
- **Session card (glance)**: `raised`, border `line2`, radius 11, padding 12/14.
  Line 1: state icon + state words ("running · turn 6"), model right in `faint`.
  Line 2: title. Line 3: latest line, 2 lines max. Optional: todo bar
  (icon, "todo 3 / 5", 4 px track, green fill). Subagent cards are dashed.
- **Open session card**: see 3.5.
- **Chips** (things a session touched): 32 high, `panel`, border `line2`, radius
  8, icon (violet), mono name, meta right (`3 ahead`, `new`, `+5 −4`). Never wrap.
- **Edges**: cubic curves, label at the midpoint in 10.5 `faint`
  ("on branch", "edited", "opened", "spawned").
- **GitHub things**: small cards inside the github region, icon + "PR #2" +
  checks state right; second line is the title.
- **Minimap**: 168×104 bottom right, `panel` at .94, ghost boxes per region,
  `accent` 1.5 px viewport frame, amber dot where something waits.

### 3.5 Open session (the chat in place)
Ring: 1.5 px `amber` when it waits on you, else `accent`. Radius 14. `panel` fill.

1. **Header**: wait pill ("waiting on you · 2m", hourglass) · title · Fork ·
   Stop (red). Second row: tags (model · effort, branch in mono, repo) and
   tokens · cost right in mono `faint`.
2. **Thread**: your message as a right-aligned bubble (`accentbg`, radius
   12 12 4 12). "Thought for 14s" in `faint` with the think icon (click unfolds).
   Assistant text at 13/1.5 with inline code in mono on `raised`. Each tool call
   is one 30 px row on `raised`: icon · tool name (600, 38 wide) · argument in
   mono · result right (`394 lines`, `+58`, `+5 −4`, `33 passed · 1m 12s`).
   Clicking a row expands its output (deep zoom shows them expanded).
3. **Permission block** (amberbg, border `#5E3F1D`): "Bash wants to run" with the
   shield icon, the command in mono, then **Allow once** (filled amber),
   **Always for git push** (outline; the words name the rule), **Deny with a
   reason** (outline, opens a one-line reason field).
4. **Composer** (DOM input over the card, per decision 0001): 38 high on `bg`,
   `@` icon, placeholder "Reply, / for commands, @ for anything in the graph",
   Send button (accent square, arrow-up icon). Hint row under it: "Enter sends ·
   Esc interrupts" left, model and effort right.

### 3.6 History drawer (196 high, from the status bar's top edge, over the graph)
Header: icon, "History", range segments (1 h · 6 h · Today · 7 d), hint
"Drag the line to see the graph as it was. Nothing moves.", **Back to live**
(green dot), Close. Body: one lane per host (icon + name in a 106 px gutter),
green bars where a session ran, an icon marker per event (session start, branch,
check passed, permission asked; coloured as in 2.3), a vertical `accent`
playhead with a tooltip ("12:58 · slot 2 asked to git push"), and a mono time
axis ending in "now 13:06". Dragging or clicking moves the graph to that time
(the existing rewind). While not live, the status bar's "Live" turns into
"As of 12:58" in amber.

### 3.7 Status bar (30, `panel`, top border `line`)
Green dot "Live" · mesh icon "fleet" · one entry per host with its icon
(offline ones `faint`, "mimir offline") · (right) key hints in `faint`:
"Space+drag pans · scroll zooms · double-click opens in place · ⌫ goes back".
Errors replace the hints for 6 s in `red`, then go to the History log. No URLs or
`ws://` here; the source address lives in `--help` and the log.

## 4. Behaviour

### 4.1 Keys and pointer
| Input | Does |
|---|---|
| `[` | toggle the lens drawer |
| `H` | toggle History |
| `⌘K` / `Ctrl K` | focus search; typing filters live, Enter jumps |
| `⌫` / Back button | previous camera place; Forward redoes |
| Double-click a session | open it in place (camera eases to fit the card) |
| Esc | close the topmost drawer, else interrupt the focused session, else close the open card |
| Space+drag, middle-drag | pan; wheel zooms around the pointer |
| `F` / Fit | fit everything the lens shows |
| Fleet / Host / Session (top bar) | every host; the selection's host (else the first with sessions); the selected session opened (else the one that waits longest) |
| `V` / Graph · Columns (first in the top bar) | the other view; the choice is kept between runs |
| Select a session, or a repository, branch or file of the chain | its arrows (session → repository → branch → file) are in the accent, the others quiet |
| Click a folder's row among a host's files | put its files away; again shows them |
| `1`…`6` | pick lens 1…6 from the rail |

### 4.2 Motion
Drawers slide 160 ms ease-out, without fading. Camera moves ease 220 ms. A new
event pulses the minimap dot once. No motion at all in `--screenshot`.

### 4.3 Semantic zoom (unchanged rules, new look)
Fleet: host regions with a count per state, session = icon dot. Hosts: slots +
session pills (icon + title). Glance: the cards above. Open: 3.5. Deep: tool
rows expanded. Text under 9 px on screen is not drawn; icons are drawn down to 8 px.

### 4.4 Needs you
The pill counts pending permissions and questions across the fleet; clicking
it flies to the oldest one and opens it. The rail badge shows the same number.

### 4.5 Empty, loading, error
No source: graph shows a centred card "Not connected to vpilot" + the reason +
Retry. Empty lens: "Nothing matches this lens" + Clear filter. These use the
same card style, not plain text.

### 4.6 Where the inspector's facts went
State, model, effort, branch, repo, tokens, cost → the open card's header
tags. Edges → visible as chips and edges. Raw properties → a "Details" row at
the end of the open card's thread (folded). A selected non-session node (file,
branch, PR) shows a small popover under it with its properties and actions.

## 5. Plan (smallest number of steps, each one PR, each ends with a screenshot compared to the target)

**Status (0.9.0): done.** Steps 0-3 shipped in 0.7.0 (#32). Step 4 and the
1:1 pass shipped in 0.9.0 (#34): motion, the needs-you jump, errors in the
status bar, the Details row, and a live test in a real window against the
real vpilot. What still differs, and why, is in
[target-remaining.md](target-remaining.md).

**Step 0: the target scene as demo data (S).**
`vatlas --demo target` loads exactly the mockup's content (drakkar with slot 2
waiting on `git push`, slot 1 running, the host session, the subagent, muninn,
mimir offline, github PR #2 and #402, the 6 h of history in §3.6). Copy
`docs/mockups/target/` into the repo. Test: `vatlas --screenshot --demo target
--size 1440x900` runs headless. From here on every step compares that
screenshot with `Target.png` side by side in its PR.

**Step 1: tokens and icons (M).**
- `src/theme.vlt`: the §2.1 tokens as `Rgba` constants; `assets/atlas.css`
  uses the same values (generated from `theme.vlt` by `build.rs`, so one source).
- `src/icons.vlt`: the icon set as path data (copied from the mockup's
  `<symbol>`s), parsed once with `kurbo::BezPath::from_svg`; circles and rects
  turned into paths.
- `scene.vlt`: new `Mark::Icon { icon, at, size, colour }`; `paint.vlt` strokes it
  (1.7 px at 24, scaled, round caps and joins).
- Shell icons: enable `blitz-dom`'s `svg` feature and use inline `<svg>` with
  the same path data. If Blitz 0.2 cannot draw it, fall back to `<img>` with a
  data URI made at build time by vello_cpu from the same paths.
- Tests: every `Kind`, state and tool name maps to an icon (exhaustive match);
  an icon mark renders non-empty pixels headless.

**Step 2: the shell (M).**
- Top bar per §3.1, rail per §3.2, lens drawer per §3.3, status bar per §3.7.
- Delete the right inspector column and the timeline row; History drawer per §3.6
  on the existing `timeline_at` / `rewound` state.
- The canvas origin is now (56, 52): replace the hard-coded (210, 44) in
  `ui.vlt` and the CSS comment by one constant both read.
- State: `drawer: Option<Drawer>` (Lenses | History), `lenses_pinned: bool`
  (persisted with the saved lenses); keys from §4.1.
- Tests: pointer → canvas mapping with each drawer open; Esc order; pinned survives restart.

**Step 3: the graph's look (L).**
- Regions, slots (label on the border), glance cards, subagent dashed, chips
  (no wrap), edge labels, GitHub cards, offline host, empty slot button, minimap,
  all per §3.4 and the tokens.
- Open card per §3.5: header with pill and Fork/Stop, tags row, bubble, thought
  line, tool rows, permission block with three buttons, composer and hint row.
- Inspector facts moved as §4.6.
- Tests: scene snapshot tests per zoom level for the target scene (mark kinds,
  positions within 1 px, colours from `theme`); hotspots for Allow/Always/Deny,
  Fork, Stop, Send still hit.

**Step 4: feel and release (S).**
§4.2 motion, §4.4 needs-you jump, §4.5 empty and error states. Live test on
drakkar in the CPU window against the real vpilot (never `--gpu`), and in headless
Weston (pixman) with 0 GPU libraries mapped. README screenshots replaced.
Release as the next minor and pin it in dotfiles.

Steps 2 and 3 both need step 1 and touch different files (shell vs scene), so
they can run in parallel. Done means: the three headless screenshots of
`--demo target` at 1440×900 match the three target PNGs in layout, colour and
icons (fonts render the same because both use Inter and JetBrains Mono), and the
same window works live on drakkar.
