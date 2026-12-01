# Tester briefing: due times and reminders

## Server
### What changed

- `libs/types`: `ReminderPreset` (the 13 wire names of ADR 0143, in order), `ReminderKind`, `TaskField.DueTime` and `TaskField.Reminders` after `DueDate`, `RuleIssue.DueTimeInvalid` and `RuleIssue.RemindersInvalid` after `DueDateInvalid`, `TASK_REMINDERS_MAX = 2`, `REMINDER_ALL_DAY_TIME = '09:00'`.
- `libs/core`: `WallTime`, `parseWallTime`, `normalizeDueTime` (HH:MM 00:00–23:59, needs a date), `normalizeReminders` (distinct, preset order, at most two, of the due's kind, none without a date); `dueTime` and `reminders` on `Task`, `TaskDraft`, `TaskPatch`. `updateTask` cascades: clearing the date clears the time and the reminders; adding or removing the time without naming `reminders` clears them; moving the date or the time keeps them. `dueWindowOf`, `listTasks`, `nextTask` and `dueNow` take the wall-clock `time` now beside `today`: a task due today at a minute earlier than now is overdue.
- `apps/api`: project store schema version 6 (`tasks.due_time TEXT`, `tasks.reminders TEXT NOT NULL DEFAULT '[]'`; the lead renumbers it to 7 after `task-recurrence` takes 6), `SqliteTaskStore` reads and writes both and the delete tombstone scrubs them, `taskJson` answers `due_time` and `reminders`, the owner add and update bodies and the MCP `add` and `update` take them (an unknown preset fails the schema), `show` and `list` print `· due 2026-12-04 14:30 · reminders at the due time, 1 day before`, the MCP scope computes `wallTimeInTimeZone` in the owner's zone, a move carries both fields, `discovery-copy` lists both parameters. The day email reads the windows at 00:00, so it still judges the day by its date.

### Red commits and the failure they printed

- `da21d503` test(core) add/update: `Error: normalizeDueTime is not implemented for`, `expected 'nothing_to_update' to be 'due_time_invalid'`, `expected [ 'due_date' ] to deeply equal [ 'due_date', 'due_time', 'reminders' ]` (40 failed, 276 passed).
- `efdb94c7` test(core) time-aware overdue: `expected 'today' to be 'overdue'`, `expected { count: 4, overdue: +0 } to deeply equal { count: 4, overdue: 1 }` (5 failed).
- `f14b2c21` test(api): `TypeError: wallTimeInTimeZone is not a function`, `expected [ { version: 5 } ] to deeply equal [ { version: 6 } ]`, `Error: no such column: reminders: SQLITE_ERROR`, `expected 422 to be 201` (36 failed, 53 passed in the six files). `pnpm typecheck` was red between `da21d503` and `19737e7e` (Vitest does not typecheck).
- Green: `c1cc8255`, `7fcd0033`, `19737e7e`.
- Pin: the `mcp-grant-scopes` row `update` with `due_time` and `reminders` on a project outside a selection answers exactly as an unknown project.

### How to run

`pnpm --filter @todz/core test:unit`, `pnpm --filter @todz/types test:unit`, `pnpm --filter @todz/api test:unit` (or `npx vitest run test/owner-task-due-time.test.ts test/mcp-due-time.test.ts` in `apps/api`), `pnpm typecheck`, `pnpm --filter @todz/repository-shape test:unit`.

### Hypotheses to attack

- A timed task due today turns overdue at the first minute after its time in the owner's zone and never before (`mcp-due-time.test.ts` uses 00:00 and 23:59 against the real clock in UTC).
- A store at version 5 upgrades with every old task reading no time and no reminders; a corrupt `reminders` column throws `tasks.reminders of task N is not valid`.
- The cascade is identical on the owner API, MCP and the core (one code path, `updateTask`).
- An app from before this change keeps working: the task JSON gains two keys only; the only known break is an older app's history panel on a task whose time or reminders changed (new history fields), as ADR 0143 says.

## Reminder engine (TodzKit)
What changed (pure logic, ADR 0144; nothing on screen yet, the lead wires the notification center, the ribbon and the notch):

- `ReminderMoment`: a preset, a due date and an optional due time give the instant a reminder fires in a time zone, and the wall-clock `DateComponents` (no zone) a calendar trigger uses. Minute and hour presets subtract elapsed time; day presets keep the wall-clock time; all-day presets fire at 09:00 local. A time a spring-forward skips fires at the next time that exists (02:30 → 03:30 in New York on 2026-03-08); a repeated time fires at its first occurrence (02:30 CEST in Berlin on 2026-10-25). A preset of the other kind has no moment.
- `ReminderPlan`: the reminders of open tasks, soonest first, each with the identifier `reminder.<project>.<number>.<preset>`; `pending(now:)` keeps the 48 soonest strictly after now; `nextMoment(after:)`; `openTasks`. `ReminderIdentifier` builds and parses `reminder.` and `snooze.` identifiers.
- `ReminderReconcile`: from the wanted reminders, the pending requests and the open tasks, the identifiers to remove and the reminders to add. A changed title, date, time or moment replaces; a snooze stays while its task is open; anything not `reminder.`/`snooze.` is never touched; a second run has nothing to do.
- `ReminderAnnouncer`: waits (injected `pause` and `now`) for the next moment, announces each reminder whose moment it saw ahead and that passed at most 5 minutes ago, stays quiet and never replays while the proactive gate is quiet, and re-arms on every `refresh()`.
- `AppModel.reminderTasks` and `reminderPlan`: the open tasks of the visible workspaces (a locked-away workspace contributes nothing), with the outbox applied, so a reminder set in the app is planned before the server answers.

How to run: `swift test --filter Reminder` in `apps/macos/TodzKit` (60 tests in 10 suites).

Red first: commit `b1610394` (stubs), `swift test --filter Reminder` printed `✘ Test run with 60 tests in 10 suites failed after 0.081 seconds with 62 issues.`, for example `Expectation failed: plan.reminders.map(\.identifier) == ["reminder.acme-inbox.1.1_day_before", "reminder.acme-inbox.1.at_time"]` and `Expectation failed: bench.announcer.latest == expected`. Green: the commit after it, `✔ Test run with 60 tests in 10 suites passed`; the whole package `✔ Test run with 1978 tests in 173 suites passed`.

Hypotheses for the tester (unproven until walked):

- A reconcile never duplicates a pending reminder and never touches another feature's request.
- A task moved to another time, renamed, completed or deleted leaves no stale reminder after the next reconcile.
- The announcer never announces a reminder set for a moment already past, and never replays one skipped during a quiet Focus.
- Found while building: `Calendar.date(bySettingHour:…)` ignores its matching policy on a spring-forward day and answers 03:00 for a skipped 02:30; `nextDate(after:matching:)` honours `.nextTimePreservingSmallerComponents` and answers 03:30.

## Mac views
### What changed

- TodzKit (pure, tested): `DueRule` (time-aware overdue), `DuePhrase` (day, time, overdue), `AlertChoices` and `AlertSlot` (the two Calendar alert slots), `WallTime.date(on:in:)`, `DueTimeChoices` (default 9:00 and the quick times 9, 12, 15, 18), `WidgetTimelineMoments` (when a timed task turns overdue), `AppModel.wallTime`. `MenuBarRowMeta` now takes `wallTime` and carries `due` and `hasReminders`; `WidgetSnapshotTask` gains `dueTime`, `hasReminders` and `isPastDue(on:at:)` and still decodes an older app's file.
- Copy: history lines for `due_time` and `reminders` (owner and agent), the two rule issues, the 13 preset names, chip and menu labels, `ReminderCopy` (`notificationBody(due:)`, `done`, `snooze`, `ribbonLine(time:title:)`, `notchLine(time:title:)`, `name(of:)`), `TaskRowCopy.due(_:)`, `DayFormat.time(_:)`. 31 new keys in all ten locales.
- Views: `DueTimeChip`, `ReminderChip` (+ `ReminderMenuContent`), `ChipSurface` (capsule, 28 pt, `.fill.quaternary`, hover and pressed fills, padding 10 to match PR #153's `ChipStyle`; label and behaviour are separate from the surface), `TaskScheduleMenus` (Due time and Remind me submenus on window rows, popover rows and the Task menu), `ReminderGlyph`, due text on window rows, popover rows and Up next, widget rows and Next up, widget timeline entries one minute after each timed task.

### Open question for the lead

`ReminderCopy.notificationBody(due:)` takes a `DuePhrase` (build it with `DuePhrase(dueDate:dueTime:today:wallTime:isDayShown: true)`), not a string. Times follow the locale: English reads "2:30 PM", not "14:30".

### How to run

- `cd apps/macos/TodzKit && swift test` (1978 tests, 173 suites, green).
- `bash scripts/verify-macos.sh` (builds Debug into `apps/macos/build`; I ran xcodebuild with `CODE_SIGNING_ALLOWED=NO`).
- `pnpm --filter @todz/repository-shape test:unit` (681 tests, green).

### Red-first

Red commit: `test(macos): due phrases, time-aware overdue, alert slots and widget times, red`. Failures it printed, for example: `Expectation failed: isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: WallTime(hour: 14, minute: 31))`, `Expectation failed: two.chosen(in: .first) == .fifteenMinutesBefore`, `Expectation failed: timed.dueTime == halfPastTwo`, `Expectation failed: hoursApart == 12`. The stubs returned wrong values. The Copy and views have no unit test target: they are proved by the String Catalog test, xcodebuild and the renders.

### Renders (offscreen, in-process; never the live app)

`.pr-media/task-reminders/`: `chips-en-light.png`, `chips-ar-dark.png`, `window-en-light.png`, `popover-en-light.png`, `widget-en-light.png`. The harness is a scratch copy of `todz-loop/notes/mac-render` compiled against this branch (app and widget sources).

### Hypotheses to check

- A task due today at a time earlier than now's wall clock reads "Overdue · <time>" in red (window, popover, Next up and list widget); an untimed task due today never does; the minute of the time itself is not overdue.
- The time chip is disabled with the help "Set a due date first" on an undated task; opening it on an untimed task writes 09:00, the picker edits it, "Remove time" clears it and the reminders with it.
- The bell menu offers the nine timed presets when the task has a time and the four all-day ones otherwise, never offers in one section the preset chosen in the other, and shows "Notifications are off for todz." with a button that opens the Notifications pane when `notificationAccess == .denied`.
- The context menus ("Due time", "Remind me") are enabled only with a due date; "Remind me" sets one reminder.
- A widget snapshot written by the previous app still decodes; the widget redraws a minute after a timed task's time.
- Arabic reads right to left in the chips and the menu.

### Gaps I know about

- The bell chip's capsule did not draw in the offscreen render (a `Menu` label outside a real window); check it live in the inspector.
- The window render did not show the inspector (offscreen); the chips scene stands in for it.
- The morning glance digest and the Shortcuts snippet still judge overdue by date only (their snapshots are built in files I do not own).
- Overdue text does not tick by itself at the minute boundary in the window and popover; it updates on the next render.
- The pre-existing row sublines moved from `.subheadline` to `.callout`.

### Chip row in the open-in-place card (second task)

- `TaskChipRow` (project and Move to, due date with its time, Repeat, bell) is the chip row of the window's card (`ExpandedTaskRow`) and of the popover's open task (`MenuBarExpandedRow`, which wraps into two rows when 400 pt is too narrow). Every chip is `ChipStyle` (`.chip()`); `ChipLabel` is the glyph, text and chevron inside it. The separate time chip, `ChipSurface` and `DueDatePicker` are gone: the time is edited inside the due date chip's popover (`DueTimeEditor`: Add time, a time field, Remove time). The inspector uses the same `DueDateChip` and `ReminderChip`.
- `Copy/AccessibilityCopy.swift` and `Copy/MenuBarCopy.swift` now handle `RibbonContent.reminder` (needed to compile with the lead's uncommitted `RibbonContent.swift`); new key `todz, reminder: %@` in ten locales.
- Renders in `.pr-media/task-reminders/`: `card-before-{window-en-light,window-ar-dark,popover-en-light,popover-ar-dark}.png` (origin/main's card, rendered from a throwaway worktree) and `card-after-*` with the same names. The earlier chips, row and widget renders were deleted by this run.
- Week strip (#158): its rows are `MenuBarRow`, so they show the same due phrase and bell; nothing to fix. The phrase repeats the day under the day header.
- Hypotheses: the due date chip reads "Today 11:30 PM" (red when overdue); tapping it opens the date, the time editor and Clear; the bell chip is dimmed and disabled without a date; Reduce Motion crossfades chip changes.

## Mac wiring (lead)

- `NotchPresence`: `.reminderArrived` peeks a collapsed notch without focus and holds it 4 s (`NotchTimer.announceHold`), a pointer turns it into an ordinary peek, an open notch ignores it. Red 8db21378, green 8acd7715.
- `RibbonCoordinator.announce(_:)`: a reminder unfolds the accent pill with "14:30 · title" whatever the ribbon switch and cadence say, replaces a ribbon already showing, skips a locked screen or an open popover. Red 7faa6124 (the red run hung at the first frame and was stopped), green after.
- `ReminderReconcile` compares the title, body and trigger it reads back, so a notification's user info holds only its identifier.
- App: `Todz/Reminders/ReminderCenter.swift` (UNUserNotificationCenter: categories Done and Snooze 10 minutes, hidden preview "Reminder", permission asked when `remindersSetCount` grows), `ReminderScheduler.swift` (reconcile and rearm on every plan change, lock, wake, clock, time-zone and defaults change), `AppDelegate+Reminders.swift`, the notch peek line in `NotchPeek`.

### Hypotheses to attack

1. A reconcile never duplicates a pending reminder. Break it by reconciling twice, and after a rename.
2. Locking a workspace removes its pending reminders before they fire. Break it by locking with a reminder one minute ahead.
3. The notch peek never takes focus. Break it by typing in another app while it peeks.

### Known gaps

- The live notification, its Done and Snooze buttons and the permission prompt are not exercised: posting on the owner's screen is forbidden in this run.
