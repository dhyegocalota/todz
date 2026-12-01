# Tester briefing: the reminder engine (TodzKit)

## Engine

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
