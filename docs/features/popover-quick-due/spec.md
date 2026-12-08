# Popover quick due

**Status:** Shipped 2026-12-08
**Tier:** 🟡 (a pure model and one combined write in TodzKit, one picker shared by the inspector and every task menu, one gesture changed in the popover; no server, no schema)
**Owner approval:** approved 2026-12-08: "quero poder facilmente mover a data de um item a partir do botao direito no menubar ou a partir do notch com botao direito; tambem quero poder dar 2 cliques no item a partir do notch e menubar e abrir inteiro no app sacou? faz isso, publish, deploy tudo certinho", then the same day: "o due date + due time selector deveria ser unificado e more like slack app look-n-feel sabe? com pre-definidos, é facilk selecionar pre-selecionados, mas é facil tambem selecionar dia e horario custom." Every pick below is the loop's call.
**ADRs:** [0152](../../adr/0152-a-popover-double-click-opens-the-task-in-the-window-and-every-task-menu-moves-its-due-date.md), amending [0135](../../adr/0135-a-double-click-opens-a-task-in-place-with-its-title-in-edit-mode.md) for the popover
**Not changing:** the server, the window's double-click (it still opens in place), Return in the popover (it still opens in place), Remind me, the reminder rules

## Problem

From the menu bar popover or the notch, a task's date cannot be moved: the context menu has Due time and Remind me but no date. The inspector sets the date and the time in two separate steps. A double-click opens the row in place inside the popover, while the owner wants it to open the task whole in the app.

## Goals

- One **Due date** submenu in every task context menu (popover, notch, window) and the Task menu, in place of Due time: Today, Tomorrow, Tomorrow at 09:00, Next week (the coming Monday), Custom…, a divider, Remove time, No date. A preset without a time keeps the task's time; the entry that would change nothing is disabled.
- One picker, Slack-like, for Custom… and the inspector's due chip: the presets as rows (title, the day on the right, a check on the current one), then a calendar, Add time or a time field with Remove time, and No date, Cancel and Save (Return saves, Esc cancels).
- A double-click on a popover or notch row opens the window on that task with the inspector shown, as Open in todz and ⌘O do. A click still only focuses the row; Return still opens it in place. Custom… from the popover or the notch opens the window on the task with the picker as a sheet.

## Non-goals

- Other presets (This weekend, Later today).
- A linger animation when a Today row moves away: the row leaves with the list's own motion, as a moved task already does.

## Design

`DueDateChoice` (TodzKit): `today`, `tomorrow`, `tomorrowMorning` and `nextWeek`, with `dueDate(today:)`, `dueTime(keeping:)` and `isCurrent(dueDate:dueTime:today:)`. `AppModel.updateDue(task:dueDate:dueTime:)` writes the date, then the time, each only when it changes. `DuePicker` and `DuePresetRow` (app, `Shared/`) are the picker; `DueDateChip` shows it in a popover; `MainWindow` shows it as a sheet for `MainWindowState.duePickerTask`. `TaskScheduleMenus` holds the submenu and takes what Custom… does from its host. `MenuBarRow` reveals the task on a double-click and asks for the window through `MainWindowState.isMainWindowRequested`, which the menu bar label opens.

### Data flow

Preset or Save → `AppModel.updateDue` → one or two outbox changes → the owner API, as the inspector already did. Today's list, This week, the chips and the count follow the model.

### Failure handling

The writes go through the existing path: offline they wait in the outbox and show at once; a refusal shows the existing error.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Where do the dates sit | top level / a submenu | One Due date submenu, the same in every task menu (loop's call) | 2026-12-08 |
| Next week | today plus seven / the coming Monday | The coming Monday (loop's call) | 2026-12-08 |
| Popover Return | open in window / open in place | Still opens in place, so the keyboard keeps the card (loop's call) | 2026-12-08 |
| Presets | date only / with a time | Today, Tomorrow, Next week keep the time; Tomorrow at 09:00 sets it, as Slack's "Tomorrow at 9:00" (loop's call) | 2026-12-08 |
| Where Custom… opens from the popover | a popover on the row / a sheet in the window | A sheet in the window, on the task (loop's call) | 2026-12-08 |

## Test strategy summary

Red-first Swift Testing for `DueDateChoice` (each weekday, month and year ends, clock changes, the kept time, current) and `AppModel.updateDue` (which writes, in which order); offscreen renders of the picker; a Debug build walk of the menus, the picker and the double-click by the tester.
