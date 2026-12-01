# UI comfort

**Status:** Shipped 2026-12-01
**Tier:** 🟡 (look and sizes across the three Mac surfaces, one new token enum, one image compositor and a coordinator change; no server, no schema, no new entitlement)
**Owner approval:** approved 2026-12-01 (the v1.3 list the owner approved on 2026-12-01, loop PROMPT.md, v1.3 NOW), items 1, 4, 9 and 10: "o design do app, menubar e widgets tudo muito pequeno, hard to click, nada friendly… make sure que todo o UI/UX tá mais amigável e mais sexy"; "no menubar não preciso ver que veio do cursor ou whatever agent"; "o ribbon tinha que ter alguma cor pra chamar um pouco mais de atenção"; "toda vez que uma task for add, faz uma animação sucinta mas sexy no menubar pra deixar claro que o número de task aumentou ou diminuiu". Every pick is the loop's call and is recorded in [design.md](design.md).
**ADRs:** [0129](../../adr/0129-comfort-is-one-token-set-in-todzkit-with-targets-of-28-points-in-the-app-and-24-in-the-popover-and-one-step-up-the-type-ramp.md), [0130](../../adr/0130-the-menu-bar-and-the-widgets-never-say-which-agent-made-a-task-and-the-window-still-does.md), [0131](../../adr/0131-the-ribbon-is-an-opaque-brand-accent-pill-drawn-as-a-colour-image-not-a-template.md), [0142](../../adr/0142-a-change-in-the-menu-bar-count-rolls-the-digit-with-an-accent-pulse-in-timed-frames-and-a-burst-coalesces-into-one-roll.md)
**Not changing:** behaviour of any row, field or menu (the click model, the expanded task, Copy, Move to…, the destination step and recurrence belong to their own lanes), the server, the sync, the String Catalog's other keys, the accent colour, the materials of ADR 0104, the notch popover (its own lane, which hosts the popover content built here)

## Problem

The window, the popover and the widgets read small: a 14 point checkbox, 13 point titles, 11 point meta lines, rows about 30 points tall, a hover that barely shows and empty states that are grey text. The popover and the widgets name the agent that made each task, which the owner does not want on a glance surface. The ribbon is monochrome and easy to miss. The menu bar count changes silently.

## Goals

- One `ComfortMetrics` token set in TodzKit, used by the app and the widget extension: hit targets of at least 28 points in the window and the widgets and 24 in the popover, one-line rows of 44 (window) and 40 (popover), a composer of 40, strip rows of 32.
- The type ramp one step up the system text styles, a 400 by up to 600 popover, `RowHighlight` hover, pressed and focus states, a larger sidebar, no row separators in the window list, friendlier empty states with an accent symbol and an action, and the Next up widget with its title first and a Done capsule (design.md §1 to §5).
- No agent attribution in the popover, the ribbon or the widgets; the window keeps it.
- The ribbon as an opaque brand-accent pill with white content, including the Increase Contrast variant.
- Every change of the menu bar count rolls the digit (up for an increase, down for a decrease) with a short accent pulse in under 600 ms, a burst coalesces into one roll, and Reduce Motion crossfades.
- All new copy in the ten locales.

## Non-goals

- Any behaviour change of a row or a field, the expanded task, the destination step, drag to move, recurrence glyphs or the notch.
- A new colour, a custom font, custom point sizes or illustrations.
- A setting to turn the comfort sizes off.

## Design

See [design.md](design.md): tokens (§1), window (§2), popover (§3), ribbon (§4), widgets (§5), copy (§6), accessibility (§7) and every pick (§8). The count animation is specified by ADR 0142 and the tests of `CountRoll` and `CountRollCoordinator`.

### Failure handling

An accent colour missing from the asset catalog, or an image that cannot render, is a programming error and stops with a named message; nothing falls back to a default.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Where tokens live, how type grows, popover width, list look, sidebar size, click model, destination step, ribbon accent, Next up layout, agent mark in widgets, empty states | design.md §8 O1 to O11 | the loop's call, owner approved the list in advance | 2026-12-01 |

## Test strategy summary

Red-first unit tests in TodzKit for the tokens, the sidebar step, the `expand` motion moment, the row model without an agent, the ribbon pill geometry and its pixels, and the count roll's frames, direction, pulse and coalescing with an injected pause. The Mac app builds the way `scripts/verify.sh` builds it. Before and after renders of the window, the popover, the ribbon and every widget family come from the offscreen in-process renderer and never from a launched app.
