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
- The thread scrolls by its ▲/▼ buttons until Blitz has wheel events (#4).
- A second open card's composer is not overlaid: the first one on screen is.
