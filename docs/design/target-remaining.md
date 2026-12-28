# What still differs from the target (0.9.2)

The three boards of `vatlas --screenshot --demo target --size 1440x900
[--drawer lenses|history]`, compared with `docs/mockups/target/` by a
per-pixel diff (ΔE00 > 5 counts as different, with a 1 px blur and a 1 px
shift tolerance). They were rendered on the CPU, with no GPU library mapped.

| board | at the start of the 1:1 work (0.8.0 + streams) | 0.9.0 |
|---|---|---|
| main | 0.43 %, mean ΔE00 0.75, SSIM 0.9542 | **0.31 %**, 0.67, 0.9640 |
| lenses | 0.34 %, 0.61, 0.9638 | **0.27 %**, 0.56, 0.9709 |
| history | 0.30 %, 0.69, 0.9615 | **0.43 %**, 0.67, 0.9658 |

Against 0.7.0, a plain RGB threshold of 40 found 10.7 %, 9.9 % and 10.3 % of
the pixels different.

History's number went up on purpose: the board now shows the rewound view
(below), not the live one. Its SSIM and mean ΔE00 still improved.

## What stays, and why

### Every board

| what | why it stays |
|---|---|
| The "Details · 11 properties" row at the end of the open card | Deliberate (spec §4.6): the spec asks for the folded Details row, and the picture predates it. |
| The digit shapes in "100%" | Blitz has no `font-variant-numeric: tabular-nums`. The width matches the target's; the proportional digit shapes stay. |
| 1 px anti-aliasing on scene text (the "edited" label, #402, "Start a session in slot 2", tool arguments) and the composer's send edges | Sub-pixel baseline rounding differs between vello_cpu and Chrome. Every one is within 1-2 px. |

### main and lenses

| what | why it stays |
|---|---|
| The minimap's viewport frame and the proportions of its ghosts | Data-driven. At 100 % the whole demo world fits on the canvas, so the true viewport frame covers the whole map. The picture's 60x70 frame inside drakkar is illustrative and does not match this camera. Drawing it the picture's way would also change where a click on the minimap jumps to. |
| Lens and kind counts (2 vs 3, 24 vs 41, 4 vs 5 …) on the lenses board | The counts are computed from the demo graph; the picture's counts are illustrative. |

### history

The decision (spec §3.6): `--drawer history --demo target` opens rewound to
slot 2's push request, the same state a click on that marker leaves.

| what | why it stays |
|---|---|
| The status bar says amber "As of 12:15" where the picture says "Live" | While rewound, the status bar shows *As of* (§3.6). |
| The playhead at x 1252, on the marker's left edge; the picture has 1276 | The playhead sits on the marker, which is where a click on it puts it. The picture's playhead is 24 px past the marker. |
| The tooltip reads "12:15" and sits 24 px further left | It shows the event's real demo time and stays 22 px left of the playhead, the same relation as in the picture. |
| "waiting on you · 0s" instead of "· 2m" | The wait starts at 13:04 on the live clock, so a view rewound to 12:15 cannot honestly show 2m. A rewind to before a wait's start reads 0s. |

## The checklist

Closed: the shell (SH01-SH10), the lens drawer (LE01-LE06), History
(HI01-HI08), the scene (SC01-SC24, SC27), the fleet's look (FL01-FL05),
semantics (SE01, SE02, SE05) and motion (MO01-MO04).

Justified and kept: SC25/SC26 (the minimap), SC28 (the Details row is
there on purpose), SE03/SE04 (computed counts).

## Verified in a real window

On X11 (Xvfb, xdotool), CPU only, with 0 GPU libraries mapped at start and at
the end of every run:

- The window opens framed as `Target.png`.
- With nothing focused, `[` and `H` open and close their drawers and ⌘K
  plus typing reaches the palette. In the composer, `[` and `H` are text.
  The palette's Esc closes only the palette, and BackSpace goes back.
- A draft typed in one session stays in that session. With two cards open,
  Esc interrupts the selected session's turn first, then closes that card.
- Against the real vpilot on drakkar: a new session appeared, opened in
  place, took prompts, showed a permission, was denied with a typed reason,
  was interrupted by Esc and stopped by Stop, and showed in History.


0.9.2 (#39), against throwaway vpilot 0.8.1 daemons (their own sockets,
state, ports and mesh directory; haiku sessions):

- A fork opens with its parent's turns up to the fork point, under
  "Inherited from …", then "forked here" and its own turns.
- What is being written is drawn as markdown. Interrupted with Esc, the
  turn keeps what it had written as its reply, marked "interrupted".
- A long draft scrolls in the composer; its end and a caret stay in view.
- "Always for cargo test *": the rule vpilot 0.8.1 says the prompt offers.
- Over the mesh: a prompt sent, Stop on the card, and Stop on two marked
  sessions (one here, one over the mesh) all reached their daemons.
- "As of" in the status bar is in the local zone, as History's axis.

## Still open

- The live test in headless Weston (pixman) that the spec's step 4 names was
  done on X11 (Xvfb) instead, because Weston could not inject input.
- The composer keeps the draft's end in view, not wherever the cursor is
  moved with the arrow keys (Blitz 0.2 tells the page neither the caret
  nor the input's scroll).
- Pinning a release in dotfiles is equilibrium's job after it.
