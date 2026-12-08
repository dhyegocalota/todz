# Popover quick due

**Status:** Building
**Tier:** 🟢 (one pure model in TodzKit, one submenu shared by every task menu, one gesture changed in the popover; no server, no schema)
**Owner approval:** approved 2026-12-08: "quero poder facilmente mover a data de um item a partir do botao direito no menubar ou a partir do notch com botao direito; tambem quero poder dar 2 cliques no item a partir do notch e menubar e abrir inteiro no app sacou? faz isso, publish, deploy tudo certinho". Every pick below is the loop's call.
**ADRs:** [0152](../../adr/0152-a-popover-double-click-opens-the-task-in-the-window-and-every-task-menu-moves-its-due-date.md), amending [0135](../../adr/0135-a-double-click-opens-a-task-in-place-with-its-title-in-edit-mode.md) for the popover
**Not changing:** the server, the window's double-click (it still opens in place), Return in the popover (it still opens in place), Due time and Remind me, the inspector's date picker

## Problem

From the menu bar popover or the notch, a task's date cannot be moved: the context menu has Due time and Remind me but no date. A double-click opens the row in place inside the popover, while the owner wants it to open the task whole in the app.

## Goals

- A **Due date** submenu above Due time in every task context menu (popover, notch, window) and in the Task menu: Today, Tomorrow, Next week (the coming Monday), a divider, No date. The entry matching the current date is disabled; No date is disabled when there is no date.
- A double-click on a popover or notch row opens the window on that task with the inspector shown, as Open in todz and ⌘O do. A click still only focuses the row; Return still opens it in place.

## Non-goals

- Other presets (This weekend, Later) and a date picker inside the popover: any other date is a double-click away in the inspector.
- A linger animation when a Today row moves away: the row leaves with the list's own motion, as a moved task already does.

## Design

`DueDateChoice` (TodzKit) is an enum of `today`, `tomorrow` and `nextWeek` with `dueDate(today:)`: today, today plus one, and the first Monday after today. `TaskScheduleMenus` (app, `Shared/`) renders the submenu first, from `DueDateChoice.allCases`, and calls `AppModel.updateDueDate(task:dueDate:)` with the date worked out at the click, so the popover, the window's context menu and the Task menu all get it. `MenuBarRow` swaps its double-tap from `open` to `reveal`.

### Data flow

Menu entry → `AppModel.updateDueDate` → the outbox and the owner API, as the inspector's date picker already does. Today's list, This week and the count follow the model.

### Failure handling

The write goes through the existing path: offline it waits in the outbox and shows at once; a refusal shows the existing error.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Where do the dates sit | top level / a submenu like Due time | A Due date submenu, the same in every task menu (loop's call) | 2026-12-08 |
| Next week | today plus seven / the coming Monday | The coming Monday (loop's call) | 2026-12-08 |
| Popover Return | open in window / open in place | Still opens in place, so the keyboard keeps the card (loop's call) | 2026-12-08 |

## Test strategy summary

Red-first Swift Testing for `DueDateChoice` (each weekday, month and year ends, the clock changes); a Debug build walk of the popover's context menu and double-click by the tester.
