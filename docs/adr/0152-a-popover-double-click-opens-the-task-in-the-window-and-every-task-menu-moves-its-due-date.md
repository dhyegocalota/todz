# 0152. A popover double-click opens the task in the window, and every task menu moves its due date

- Status: Accepted (the loop's call)
- Date: 2026-12-08
- Deciders: Claude (the loop's call, under the owner's order of 2026-12-08: "quero poder facilmente mover a data de um item a partir do botao direito no menubar ou a partir do notch com botao direito; tambem quero poder dar 2 cliques no item a partir do notch e menubar e abrir inteiro no app")
- Inspired by: [0135](0135-a-double-click-opens-a-task-in-place-with-its-title-in-edit-mode.md), [0145](0145-the-popover-shows-the-next-seven-days-as-a-collapsed-strip-capped-at-eight-rows.md)
- Amends: [0135](0135-a-double-click-opens-a-task-in-place-with-its-title-in-edit-mode.md), for the popover only

## Context

ADR 0135 made a double-click on a popover row open it in place, as the window does. The owner now wants a double-click on a row of the menu bar popover or the notch (which hosts the popover's view) to open the task whole in the app, and wants to move a task's date from its context menu there. The context menu offers Due time and Remind me, both disabled until a date exists, but no way to set or move the date itself.

## Decision

- In the popover and the notch, a double-click on a row opens the window on that task with the inspector shown, exactly as Open in todz and ⌘O do. A click still only focuses the row, so nothing waits out the double-click interval. Return still opens the row in place, so the keyboard keeps the in-place card. The window's own double-click is unchanged.
- The date and the time are picked in one place, the way Slack schedules a message (the owner, the same day: "o due date + due time selector deveria ser unificado e more like slack app look-n-feel ... com pre-definidos, é facil selecionar pre-selecionados, mas é facil tambem selecionar dia e horario custom"). Every task context menu (the popover's, the notch's, the window's) and the Task menu have one **Due date** submenu in place of Due time: **Today**, **Tomorrow**, **Tomorrow at 09:00**, **Next week** (the coming Monday), **Custom…**, a divider, **Remove time** and **No date**. A preset without a time keeps the task's time; the one that names a time sets it. The entry that would change nothing is disabled.
- **Custom…** and the inspector's due chip open the same picker: the presets as rows with their day on the right and a check on the current one, then a calendar, an optional time (Add time, a time field, Remove time), and No date, Cancel and Save. From the popover or the notch, Custom… opens the window on the task with the picker as a sheet, because a context menu cannot host a calendar and a popover over the menu bar panel closes with it.
- A date and a time saved together are written date first and only when they change, so keeping the time keeps the reminders. The dates come from `DueDateChoice` in TodzKit, counted in calendar days on the owner's today, so a clock change never moves them.
- The popover's row opens the window through the app's own request (the menu bar label opens it, as for a Dock click), because the notch hosts the popover's view outside any SwiftUI scene.

## Alternatives considered

| Option | Pros | Cons | Why not |
|--------|------|------|---------|
| Double-click opens the window; Return opens in place; a Due date submenu in every task menu (chosen) | the owner's two gestures; the keyboard keeps the card; one menu everywhere | the mouse no longer reaches the in-place card in the popover | — |
| Double-click opens the window and the in-place card goes away | one fewer state | the keyboard loses a quick look without leaving the popover | removes something that works |
| Date entries at the top level of the popover's menu | one click fewer | a long menu that differs from the window's | breaks the same-control-everywhere rule |
| A date picker inside the popover's menu | any date | a context menu cannot host a calendar; a popover over a popover | Custom… opens the same picker in the window |
| Separate Due date and Due time submenus | each control is simple | two trips to set "tomorrow at nine"; the owner asked for one | not unified |
| The custom picker as a popover on the popover's row | stays in the popover | the menu bar panel closes when the picker takes the keyboard | unreliable |
| Next week as today plus seven days | simple | lands on the same weekday, rarely what "next week" means | the coming Monday is what task apps use |

## Consequences

The popover reads as the window's shortcut: a double-click there opens the task where every field can be edited. Moving a Today task to Tomorrow or Next week from the popover drops it from Today and shows it in This week. The window and the Task menu get the same Due date submenu.

## Evidence

`DueDateChoiceTests` and `AppModelTests+Due` in TodzKit pin the dates, the kept time and the writes; the tester's walk of the Debug build pins the gestures, and offscreen renders show the picker.

## Revisit when

The owner asks for any other preset (This weekend, Later) or a date picker in the popover.
