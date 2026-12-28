# Element ids

The ids scenarios select with (`--test-driver`'s `#id`), and the model
entries (spec/model.vlt) each one drives. These are A2's ids (branch
`bdd/test-driver`, written while it was in progress); its own spec/ids.md
replaces this file when it lands, and wins where they differ.

`{card}`, `{req}` and `{id}` are graph node ids as they are (`agent:s2`,
`perm:s2/2`); a lens is its `--lens` name (`all`, `waiting`, `running`,
`today`, `repo`, `ticket`, `saved-N`), an action its `--act` name (`allow`,
`always`, `deny`, `send`, `interrupt`, `stop`, `start`, `fork`, `retry`,
`edit`), a span `1h`, `6h`, `today`, `7d`.

## The shell (DOM)

| Id | What | Model entries |
|----|------|---------------|
| `app` | the app root (keys with no text box focused) | `app.key`, `key.*`, `history.scrub.release-outside` |
| `back`, `forward` | top bar Back, Forward | `top.back`, `top.forward` |
| `crumb-{id}` | a breadcrumb | `top.crumb` |
| `search` | the search field (opens the palette) | `top.search` |
| `needs` | the N need you pill | `top.needs` |
| `zoom-out`, `zoom-in`, `zoom-fit` (`zoom-pct` text) | zoom | `zoom.out`, `zoom.in`, `zoom.fit` |
| `history-toggle` | the History button | `top.history` |
| `rail-lenses`, `rail-lens-{lens}`, `rail-saved` | the rail | `rail.lenses`, `rail.lens`, `rail.saved` |
| `canvas-box`, `canvas` | the canvas (press, move, up; wheel and pinch) | `canvas.*` |
| `composer-box-{card}`, `composer-{card}`, `caret-{card}` | an open card's composer | `composer.type`, `composer.key`, `composer.send`, `composer.unhover`, `composer.drop` |
| `suggest-{card}`, `suggest-{card}-{i}` | its / and @ suggestions | `composer.suggestion` |
| `reason-{req}` | a request's deny-reason field | `reason.*` |
| `palette`, `palette-input`, `palette-count`, `palette-empty`, `hit-{id}` | the jump palette | `palette.*` |
| `marked`, `marked-{action}`, `marked-clear` | the marked set | `marked.act`, `marked.clear` |
| `drawer-lenses` (`data-anim`) | the lens drawer | `anim.drawer.lenses` |
| `drawer-pin`, `drawer-close` | its pin and close | `lenses.pin`, `lenses.close` |
| `drawer-lens-{lens}`, `drawer-lens-saved-{i}` | its lens rows | `lenses.lens`, `lenses.saved` |
| `drawer-add`, `drawer-draft`, `drawer-save` | writing a lens | `lenses.add`, `lenses.draft.*`, `lenses.save` |
| `kind-{label}` | a kind row (no handler) | |
| `drawer-history` (`data-anim`) | the History drawer | `anim.drawer.history` |
| `span-{span}`, `history-live`, `history-close` | its buttons | `history.span`, `history.live`, `history.close` |
| `history-lanes`, `lane-{i}`, `ev-{i}-{j}`, `lane-errors`, `history-head`, `history-tip` | the lanes and playhead | `history.scrub.*` |
| `popover`, `popover-{action}` | the popover and its actions | `popover.act` |
| `empty`, `empty-clear` | nothing to show | `empty.clear` |
| `status`, `status-live`, `status-hint` | the status bar (errors: `timer.error`) | |

## The canvas (no DOM: in the dump)

| Id | What | Model entries |
|----|------|---------------|
| `node:{id}` (tag `node`, classes role, kind, state, `selected`, `open`) | a laid-out node | `canvas.click`, `canvas.open`, `canvas.mark`, `canvas.drop` |
| `hot:minimap` | the minimap | `canvas.minimap` |
| `hot:start:{slot}` | Start a session in slot N | `slot.start` |
| `hot:allow:{req}`, `hot:always:{req}`, `hot:deny:{req}` | a request's answers (closed card: `allow` only) | `card.allow`, `chat.allow`, `chat.always`, `chat.deny` |
| `hot:fork:{card}`, `hot:stop:{card}`, `hot:stop!:{card}` | an open card's Fork, Stop, Stop session | `card.fork`, `card.stop.arm`, `card.stop.confirm` |
| `hot:up:{card}`, `hot:down:{card}` | the thread's earlier, latest | `chat.earlier`, `chat.latest` |
| `hot:think:{id}`, `hot:think:details:{card}` | a thought, the Details row | `chat.thought`, `chat.details` |
| `hot:copy:{hash}` | Copy on fenced code | `chat.copy` |
| `hot:hover:{turn}`, `hot:fork:{turn}`, `hot:retry:{turn}`, `hot:edit:{turn}` | a prompt row and its icons | `chat.prompt-row`, `turn.fork`, `turn.retry`, `turn.edit` |
| `hot:row:{call}` | a tool call row | `chat.tool-row` |
| `hot:reason:{req}`, `hot:compose:{card}`, `hot:send:{card}` | the boxes the shell lays inputs over, Send | `chat.reason-box`, `composer.box`, `composer.send-button` |
