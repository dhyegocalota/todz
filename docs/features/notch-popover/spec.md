# Notch popover

**Status:** Shipped 2026-12-01 ([PR #152](https://github.com/dhyegocalota/todz/pull/152))
**Tier:** 🟡
**Owner approval:** approved 2026-12-01 (item 13 of the v1.3 list: "popover num notch-ui bem sexy (e opcional) nao atrapalha"; the loop decided the picks N1–N5)
**ADRs:** [0140](../../adr/0140-the-notch-panel-shows-the-popover-from-the-one-display-that-has-a-notch-and-nothing-elsewhere.md)
**Not changing:** the menu bar extra, the popover's content and its actions, the other Settings rows

## Problem

On a notched MacBook with a crowded menu bar, macOS hides status items behind the notch, todz's included. The owner wants an optional, sexy popover that grows out of the notch and never gets in the way.

## Goals

- A Settings › General switch, off by default, beside the menu bar extra.
- A panel flush with the top of the notch display, black on black while collapsed.
- A one-line peek after 250 ms of hover; a click, or 400 ms more of hover, opens the popover's own content.
- Key only after a click; Esc, a click outside or the pointer leaving closes it, except while the add field has text or the destination step is open.
- Hidden in full-screen spaces; absent without a notch; follows display changes; never opens by itself; no agent attribution; Reduce Motion turns the spring into a 150 ms crossfade.

## Non-goals

- A pill on Macs without a notch (revisit in v1.4).
- The header split across the two ears beside the camera: the content sits under the notch row in v1.3.
- Activity pulses or an agent feed in the notch.

## Design

The picks are N1 A (invisible collapsed), N2 B (peek, then expand), N3 A (the notch display only), N4 A (nothing without a notch), N5 A (hidden in full screen), as in the ui-comfort design, § 11.

### Data flow

`NotchPreference` (on or off) and the screens (`NotchScreen`: frame, visible frame, safe-area top, the two auxiliary widths) feed `NotchController`. `NotchMetrics` turns the notch screen into the collapsed, peek and expanded frames. `NotchPresence` is a pure state machine over pointer, timer, click, Esc and outside-click events that returns the next state and the one timer to run. The controller runs the timer, sizes the panel and swaps its content between nothing, the peek line and the popover content.

### Interfaces

- `NotchPreference.isOnStorageKey` (`showsNotchPopover`), `isOnByDefault` (false), `registerDefaults(in:)`.
- `NotchMetrics.frames(for:)` returns nil without a notch.
- `NotchPresence.apply(_:)` returns the timer to run; `NotchVisibility.isShown(...)` decides full-screen hiding.
- Motion moments `notchPeek`, `notchOpen`, `notchClose`.

### Failure handling

No notch display: no panel. The lid closes or the notch display goes away: the panel is removed; it returns when a notch display is back. Full-screen space: ordered out until the space changes. A pointer that leaves while the add field holds text keeps the panel open until Esc or a click outside.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Which picks? | N1–N5 of design § 11.6 | The loop's call: all Recommended | 2026-12-01 |

## Test strategy summary

Red-first suites in TodzKit for the geometry, the state machine, visibility, the preference and the motion moments; an app build; offscreen renders in light and dark for collapsed, peek and expanded. The live panel is never shown.
