# 0001: An open session's chat is drawn by Vello, its composer is the DOM

Status: accepted (id_vatlas 0.4, M3 #11).

## Question

An open session node shows its whole chat: markdown and code, folded
thoughts, tool rows, a permission request with three answers, queued prompts,
the text being streamed, and a composer. Draw that with our own Vello text
layout inside the canvas, or give each open node a Blitz document of its own
and composite it into the canvas?

## Spike

Both halves were tried against the real thread of a vpilot 0.5.1 session
(`docs/screenshots/m3-*.png`):

- **Vello-native thread.** The thread is more `Mark`s in the display list
  (`src/scene.vlt`): markdown blocks (`src/chat.vlt`), code in an embedded
  monospace face (JetBrains Mono), wrapped text, cut to the card. Clickable
  parts are `Hot` marks (an area and an action) that the painter skips and
  `state.vlt` hit-tests. It zooms with the camera like every other box, is
  culled with it, and is tested without a window or GPU (the open card's
  hotspots, the code block's Copy, cutting a mark to the thread).
- **A Blitz document over the canvas.** One absolutely positioned `input`
  laid over the open card's composer, at the card's screen box and a font size
  from the zoom. It renders in the window and in the headless screenshot, and
  gives text editing, the caret, IME and paste for free.

A document per open node was not built further: it means a Blitz layout per
card per frame, composited at the camera's transform, while Blitz 0.2 leaves
wheel data and element coordinates unimplemented (#4), so the thread could
not be scrolled or hit-tested inside it anyway. A CSS `transform: scale`
for the zoom was not measured.

## Decision

- The thread is Vello-native: marks in the display list, hotspots for its
  clicks (`think:`, `copy:`, `allow:`/`always:`/`deny:`, `up:`/`down:`,
  `send:`, `compose:`).
- The composer is the DOM: one `input` laid over the open card's composer
  hotspot (`state::composer_box`), with its `/` and `@` suggestions above it.
  Enter sends (vpilot queues while a turn runs), Esc interrupts; a chip
  dragged onto it is mentioned (`@path`).

## Consequences

- Thread text is not selectable; code blocks have Copy (the clipboard through
  arboard) instead.
- The markdown is a subset (paragraphs, headings, bullets, fenced code;
  bold and code ticks dropped), in `chat.vlt`, pure and tested.
- The thread scrolls by its ▲/▼ buttons, and (0.10.0) by the wheel.
- (Until 0.10.0) a second open card's composer was not overlaid: only the first one on screen was.

## Since

- id_vatlas 0.10.0 (#23): every open card on screen gets its own `input`
  over its `compose:` hotspot (`state::composer_boxes`); a chip dropped on
  any of them is mentioned in that session's draft.
- id_vatlas 0.10.0 (#4): the CPU window takes the wheel and the pinch from
  winit before Blitz does (`src/app.vlt`), when the pointer is over the
  canvas, and hands them to the app through an id_effect queue
  (`ui::Wheel`). Over an open chat longer than its card the wheel scrolls
  the thread; elsewhere, with Ctrl, or as a pinch it zooms about the
  pointer. Blitz 0.2 still has no wheel data for the page and still panics
  on `element_coordinates`, so `onwheel` stays unused and pointer positions
  keep the fixed canvas origin.
