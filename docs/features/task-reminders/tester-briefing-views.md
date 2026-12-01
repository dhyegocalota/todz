# Tester briefing: the Mac views (plan group G3)

## What changed

- TodzKit (pure, tested): `DueRule` (time-aware overdue), `DuePhrase` (day, time, overdue), `AlertChoices` and `AlertSlot` (the two Calendar alert slots), `WallTime.date(on:in:)`, `DueTimeChoices` (default 9:00 and the quick times 9, 12, 15, 18), `WidgetTimelineMoments` (when a timed task turns overdue), `AppModel.wallTime`. `MenuBarRowMeta` now takes `wallTime` and carries `due` and `hasReminders`; `WidgetSnapshotTask` gains `dueTime`, `hasReminders` and `isPastDue(on:at:)` and still decodes an older app's file.
- Copy: history lines for `due_time` and `reminders` (owner and agent), the two rule issues, the 13 preset names, chip and menu labels, `ReminderCopy` (`notificationBody(due:)`, `done`, `snooze`, `ribbonLine(time:title:)`, `notchLine(time:title:)`, `name(of:)`), `TaskRowCopy.due(_:)`, `DayFormat.time(_:)`. 31 new keys in all ten locales.
- Views: `DueTimeChip`, `ReminderChip` (+ `ReminderMenuContent`), `ChipSurface` (capsule, 28 pt, `.fill.quaternary`, hover and pressed fills, padding 10 to match PR #153's `ChipStyle`; label and behaviour are separate from the surface), `TaskScheduleMenus` (Due time and Remind me submenus on window rows, popover rows and the Task menu), `ReminderGlyph`, due text on window rows, popover rows and Up next, widget rows and Next up, widget timeline entries one minute after each timed task.

## Open question for the lead

`ReminderCopy.notificationBody(due:)` takes a `DuePhrase` (build it with `DuePhrase(dueDate:dueTime:today:wallTime:isDayShown: true)`), not a string. Times follow the locale: English reads "2:30 PM", not "14:30".

## How to run

- `cd apps/macos/TodzKit && swift test` (1978 tests, 173 suites, green).
- `bash scripts/verify-macos.sh` (builds Debug into `apps/macos/build`; I ran xcodebuild with `CODE_SIGNING_ALLOWED=NO`).
- `pnpm --filter @todz/repository-shape test:unit` (681 tests, green).

## Red-first

Red commit: `test(macos): due phrases, time-aware overdue, alert slots and widget times, red`. Failures it printed, for example: `Expectation failed: isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: WallTime(hour: 14, minute: 31))`, `Expectation failed: two.chosen(in: .first) == .fifteenMinutesBefore`, `Expectation failed: timed.dueTime == halfPastTwo`, `Expectation failed: hoursApart == 12`. The stubs returned wrong values. The Copy and views have no unit test target: they are proved by the String Catalog test, xcodebuild and the renders.

## Renders (offscreen, in-process; never the live app)

`.pr-media/task-reminders/`: `chips-en-light.png`, `chips-ar-dark.png`, `window-en-light.png`, `popover-en-light.png`, `widget-en-light.png`. The harness is a scratch copy of `todz-loop/notes/mac-render` compiled against this branch (app and widget sources).

## Hypotheses to check

- A task due today at a time earlier than now's wall clock reads "Overdue · <time>" in red (window, popover, Next up and list widget); an untimed task due today never does; the minute of the time itself is not overdue.
- The time chip is disabled with the help "Set a due date first" on an undated task; opening it on an untimed task writes 09:00, the picker edits it, "Remove time" clears it and the reminders with it.
- The bell menu offers the nine timed presets when the task has a time and the four all-day ones otherwise, never offers in one section the preset chosen in the other, and shows "Notifications are off for todz." with a button that opens the Notifications pane when `notificationAccess == .denied`.
- The context menus ("Due time", "Remind me") are enabled only with a due date; "Remind me" sets one reminder.
- A widget snapshot written by the previous app still decodes; the widget redraws a minute after a timed task's time.
- Arabic reads right to left in the chips and the menu.

## Gaps I know about

- The bell chip's capsule did not draw in the offscreen render (a `Menu` label outside a real window); check it live in the inspector.
- The window render did not show the inspector (offscreen); the chips scene stands in for it.
- The morning glance digest and the Shortcuts snippet still judge overdue by date only (their snapshots are built in files I do not own).
- Overdue text does not tick by itself at the minute boundary in the window and popover; it updates on the next render.
- The pre-existing row sublines moved from `.subheadline` to `.callout`.
