# Popover week

**Status:** Shipped 2026-12-01
**Tier:** 🟡 (one new pure model in TodzKit, one disclosure strip in the popover and the notch that hosts it; no server, no schema)
**Owner approval:** approved 2026-12-01 (v1.3 item 15): "tambem no menu bar eu quero poder ver de forma minimzada/colapsada as upcoming tasks da semana, da? de forma friendly, sexy, seguihndo o padrao do app". Every pick below is the loop's call.
**ADRs:** [0145](../../adr/0145-the-popover-shows-the-next-seven-days-as-a-collapsed-strip-capped-at-eight-rows.md)
**Not changing:** the server, Today's rows, the window's Upcoming view, the click model of rows, the workspace selection and lock rules (the strip reads the same shown workspaces as Today)

## Problem

The popover shows Today only. The owner wants a glance at the week ahead without opening the window.

## Goals

- Under Today's rows, beside "N done today", a collapsed "N this week" strip (`calendar` glyph, chevron), the same pattern as Done today.
- Expanded with the `disclosure` motion: tasks due tomorrow through the seventh day, grouped by day under small headers ("Tomorrow", then the locale's weekday and day), in the popover's own rows with a checkbox that completes the task and no agent attribution.
- At most eight rows, then a "Show all in todz" link that opens the window on Upcoming.
- Expanded or collapsed persists in the app's defaults, collapsed by default. With nothing upcoming the strip is hidden.
- Only the shown workspaces' tasks appear; the notch popover shows it because it hosts the same view.

## Non-goals

- Pending (not yet synced) adds are not counted or listed.
- The strip does not appear on the day closed, loading or failed screens, nor while closing the day. It does appear under the empty Today state.
- Expanding scrolls the strip's header to the top (disclosure motion, instant under Reduce Motion); "Show all in todz" is a keyboard target.
- A due time on the row waits for item 14: the row's meta line is shared, so the time lands there when the model has one.

## Design

`WeekAhead` (TodzKit) takes the Upcoming schedule and today, keeps days after today up to today plus seven, and exposes the total, the shown days (eight rows at most, cut inside a day and dropping later days) and the hidden count. `AppModel.weekAhead` feeds it from `taskViews`, which already holds only shown workspaces. `MenuBarDay.showsWeekAhead` decides visibility. `WeekAheadPreference` holds the stored flag. `MenuBarDisclosureStrip` is the strip shared with Done today. Day headers use the system format for weekday and day, so every locale orders them natively.

### Failure handling

No data means no strip. Completing a task goes through the normal write and the row leaves with the strip's motion.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Window | 7 days from today / tomorrow through day 7 | Tomorrow through day 7, as briefed | 2026-12-01 |
| "App group" | the app's defaults / a widget group | The app's defaults (the popover is in-app) | 2026-12-01 |

## Test strategy summary

Red-first Swift Testing for the window, cap, time zones, DST, hidden and locked workspaces, the default and the hiding; offscreen renders for the look.
