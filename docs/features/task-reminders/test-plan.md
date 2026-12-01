# Test plan: Due times and reminders

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [ ] `libs/core/src/due-time.test.ts` — input: `normalizeDueTime('14:30')`; expected: the time; red on the stub that throws `normalizeDueTime is not implemented`
- [ ] `apps/macos/TodzKit/Tests/TodzKitTests/ReminderMomentTests.swift` — input: `15_minutes_before` on 2026-03-08 02:30 in `America/New_York`; expected: a moment, red on the missing type
- [ ] Confirmed each fails for the right reason: the failure text is recorded in `tester-briefing.md`

## Unit (server)

- [ ] `due-time.test.ts` — `'7:30'`, `'24:00'`, `'14:60'`, `'14:30:00'`; expected: `due_time_invalid`
- [ ] `add-tasks.test.ts` — a draft with a time and no date; expected: `due_time_invalid` with the draft's index
- [ ] `add-tasks.test.ts` — a timed draft with `on_the_day_at_9`; expected: `reminders_invalid`
- [ ] `add-tasks.test.ts` — an undated draft with `1_day_before_at_9`; expected: `reminders_invalid`
- [ ] `add-tasks.test.ts` — three distinct presets; expected: `reminders_invalid`; two equal presets; expected: one kept
- [ ] `add-tasks.test.ts` — `['1_day_before', 'at_time']`; expected: answered `['at_time', '1_day_before']`
- [ ] `update-task.test.ts` — clear the date of a task with a time and reminders; expected: date, time and reminders null/empty, history fields `due_date`, `due_time`, `reminders`
- [ ] `update-task.test.ts` — add a time to a task with all-day reminders, no `reminders` named; expected: reminders cleared
- [ ] `update-task.test.ts` — move the time from 14:30 to 16:00; expected: reminders kept
- [ ] `update-task.test.ts` — a time on an undated task; expected: `due_time_invalid`, nothing written
- [ ] `calendar-date.test.ts` — due today 14:30 at 14:30 and at 14:31; expected: `today`, then `overdue`; untimed due today at 23:59; expected: `today`
- [ ] `list-tasks.test.ts`, `next-task.test.ts`, `due-now.test.ts` — a timed task past its minute; expected: in the overdue window, ranked as overdue, counted as overdue
- [ ] `project-schema.test.ts` — a version 5 (or 6 after recurrence) store; expected: migrates, an old row reads `due_time` null and `reminders` `[]`
- [ ] owner routes — add, update, the cascade, the change feed answer `due_time` and `reminders`; an unknown preset is 400; a broken rule is 422 with the issue
- [ ] MCP — `add` and `update` take both fields; `show` and `list` print `due 2026-12-04 14:30` and the reminders; `list` with `due: overdue` at 14:31 in `America/Sao_Paulo` returns a task due 14:30 that day
- [ ] MCP — a project grant can set both fields only on its own project (scope check unchanged)

## Unit (Mac, `swift test`)

- [ ] `OwnerCodingTests` — a task with and without the two keys (an older server); expected: decodes, `dueTime` nil and `reminders` empty
- [ ] `TaskBoardTests` — the local cascade mirrors the server's
- [ ] `ReminderMomentTests` — each of the 13 presets; DST forward (2026-03-08, New York) and back (2026-10-25, Berlin); a zone change moves the instant but keeps 14:30 local
- [ ] `ReminderPlanTests` — done tasks, deleted tasks, locked-away workspaces and past moments are absent; only the 48 soonest
- [ ] `ReminderReconcileTests` — add, change, remove, keep; a second run with the same board changes nothing; a snooze leaves with its task
- [ ] `ReminderAnnouncerTests` — injected clock: announces at the moment, skips when the gate is quiet and never replays, catches up within 5 minutes after a wake and not after, recomputes on a board change
- [ ] `RibbonContentTests` — a reminder announces the title and the time, no agent name
- [ ] `NotchPresenceTests` — a reminder peek from collapsed, held 4 s, back to collapsed, never key; ignored when expanded
- [ ] `DueTextTests`, `MenuBarRowMetaTests`, `WidgetSnapshotTaskTests` — "Today 14:30" in `en` and `pt-BR`, time-aware overdue
- [ ] The String Catalog test — every new key in ten locales

## Prove it for real (offscreen renders, never the live app)

- [ ] The time chip and the bell chip, with their menus, `en` light and `ar` dark
- [ ] A window row and a popover row with "Today 14:30"
- [ ] The ribbon pill announcing a reminder
- [ ] The notch peek with a reminder line
- [ ] A medium widget with a timed task
- [ ] Docs: the new page in `en` and `ar` through Playwright

## Edge cases found during execution

Empty on purpose. The tester adds one checkbox per new case (input, exact expected outcome) and a regression test for each.

## Adversarial review

- [ ] Claim 1: a reconcile never duplicates a pending reminder — attack: run it twice and with a changed title; result:
- [ ] Claim 2: a timed task is overdue at the right minute in the owner's zone — attack: 23:59 and 00:00 across the zone's midnight; result:
- [ ] Claim 3: a project grant cannot set reminders outside its project — attack: an `update` with another project id; result:

## Coverage honesty

- The live delivery of a system notification, its Done and Snooze buttons and the permission prompt are not exercised: posting a real notification on the owner's screen is forbidden in this run. The adapter is thin and the decisions behind it (what to schedule, remove, announce) are unit-tested.
