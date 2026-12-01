# Due times and reminders

**Status:** Shipped 2026-12-01
**Tier:** 🔴
**Owner approval:** approved 2026-12-01 in the v1.3 list the owner approved on 2026-12-01 (loop PROMPT.md, v1.3 NOW), item 14: "faltou algo hiper mega importante: suportar due time tambem alem de date.. e com reminders opcionais simples (igual do calendar que ja vem pronto sabe? X minutos antes, etc.) que dai esses vao modifiar o comportamento do menubar e do notch"
**ADRs:** [0143](../../adr/0143-a-due-time-is-a-floating-wall-clock-time-beside-the-due-date-and-a-task-carries-up-to-two-calendar-reminder-presets.md), [0144](../../adr/0144-each-mac-schedules-its-own-reminder-notifications-from-the-synced-tasks-and-the-ribbon-and-the-notch-announce-them.md)
**Not changing:** the D1 directory, the order of tasks (a time never reorders a list), the day email, a grant's reach, the fair-use limits

## Problem

A task can only be due on a day. "Call the bank at 14:30" loses its time, and nothing tells the owner when the moment comes: neither a notification, nor the menu bar, nor the notch.

## Goals

- A task carries an optional due time beside its due date, and up to two reminders picked from Calendar's ready-made presets.
- The owner API, its change feed and every MCP tool (`add`, `update`, `show`, `list`) carry both fields (agentic-first parity); history names them.
- A timed task turns overdue once its minute has passed in the owner's zone.
- The next occurrence of a recurring task (ADR 0132) and a moved task keep the time and the reminders.
- The Mac shows the time on rows, in the popover and in the widgets ("Today 14:30", locale-aware), edits it and the reminders as chips and in the context menu, schedules local notifications with Done and Snooze, and announces a firing reminder in the ribbon's accent pill and, when the notch popover is on, in a one-line notch peek.
- docs.todz.app explains due times and reminders in all ten languages.

## Non-goals

- Custom reminder offsets, more than two reminders, reminders by place.
- Server-side pushes, email or any reminder on a device other than the Mac.
- A due time without a due date, or a time zone per task.

## Design

### Data flow

```mermaid
flowchart LR
  Agent[MCP client] -- "update due_time, reminders" --> Worker
  App[Mac app] -- "PATCH due_time / reminders" --> Worker
  Worker --> Store[(Project store, schema v7)]
  Store -- "changed" --> App
  App -- "board changed" --> Reconcile[Reminder reconcile]
  Reconcile -- "add / remove by identifier" --> Center[UNUserNotificationCenter]
  App -- "next moment" --> Announcer[Reminder announcer, injected clock]
  Announcer --> Ribbon[Ribbon accent pill]
  Announcer --> Notch[Notch peek, 4 s]
  Center -- "Done / Snooze" --> App
```

### Interfaces

The wire contract is ADR 0143's; how the Mac fires is ADR 0144's.

- `libs/types`: `ReminderPreset`, `TaskField.DueTime`, `TaskField.Reminders`, `RuleIssue.DueTimeInvalid`, `RuleIssue.RemindersInvalid`, `TASK_REMINDERS_MAX`.
- `libs/core`: `WallTime`, `normalizeDueTime`, `normalizeReminders`, `dueTime` and `reminders` on `Task`, `TaskDraft` and `TaskPatch`; `dueWindowOf` takes the wall-clock time now.
- `apps/api`: project store schema version 7; `due_time` and `reminders` in `taskJson`, the add drafts, the update patch, the MCP text; the wall-clock time now in the owner's zone beside today.
- TodzKit: `WallTime`, `ReminderPreset`, the fields on `TaskRecord`, `TaskDraft` and `TaskPatch`; `ReminderMoment` (preset to fire date), `ReminderPlan` (the wanted set) and `ReminderReconcile` (the diff); `ReminderAnnouncer`; `RibbonContent.reminder`; the notch's peek event.
- App: the time and bell chips, the context menu entries, the notification center adapter with its Done and Snooze actions, and the hooks into the ribbon and the notch.

### Failure handling

- A bad time or a reminder set that breaks a rule answers `due_time_invalid` or `reminders_invalid` (422 on the owner API, the rule sentence on MCP) and writes nothing; an unknown preset is a schema failure (400, or the MCP argument error).
- A stored time or reminder list that does not parse throws like any corrupt column.
- Notifications denied: nothing is scheduled; the ribbon and the peek still announce; the bell chip says so and opens System Settings.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Time as an instant or a wall-clock time? | instant; floating wall clock | floating wall clock (the loop's call, ADR 0143) | 2026-12-01 |
| Reminders as free offsets or presets? | offsets; Calendar presets | Calendar presets, two at most (the loop's call, ADR 0143) | 2026-12-01 |
| Reminders of the wrong kind after the time is added or removed? | refuse; map; clear | clear unless named (the loop's call, ADR 0143) | 2026-12-01 |
| Snooze length? | 5; 10; 15 minutes | 10 minutes (the loop's call, ADR 0144) | 2026-12-01 |
| Ribbon and peek during a Focus? | always; follow Respect Focus | follow Respect Focus, never replayed (the loop's call, ADR 0144) | 2026-12-01 |
| Ribbon for a reminder when the ribbon switch is off? | follow the switch; always | always, the reminder is its own opt-in (the loop's call, ADR 0144) | 2026-12-01 |
| When to ask for notification permission? | launch; first reminder set in the app | first reminder set in the app (the loop's call, ADR 0144) | 2026-12-01 |

## Test strategy summary

Red-first Vitest for the rules in `libs/core` (time, reminders, cascade, time-aware overdue), the schema migration, the owner routes and the MCP tools in `apps/api`, and the docs lists in `tools/repository-shape`. Red-first `swift test` in TodzKit for the wire decoding, the preset-to-moment math across DST and zones, the reconcile diff, the announcer with an injected clock, the ribbon content and the notch peek. Offscreen renders for the chips, a row with a time, the ribbon announcing a reminder, the notch peek and a widget with a time.
