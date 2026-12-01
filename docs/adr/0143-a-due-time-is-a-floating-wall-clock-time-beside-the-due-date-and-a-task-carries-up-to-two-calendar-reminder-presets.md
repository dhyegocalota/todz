# 0143. A due time is a floating wall-clock time beside the due date, and a task carries up to two Calendar reminder presets

- Status: Accepted (the loop's call)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the owner's 2026-12-01 request: "suportar due time tambem alem de date.. e com reminders opcionais simples (igual do calendar que ja vem pronto sabe? X minutos antes, etc.)")
- Inspired by: [0011](0011-due-dates-are-calendar-dates-and-the-caller-names-today.md), [0018](0018-the-mcp-server-reads-today-in-the-owner-s-time-zone.md), [0132](0132-a-recurring-task-completes-into-its-next-occurrence-and-the-recurrence-travels-with-the-open-one.md)

The loop's call, answering the "Revisit when tasks get a due time" of ADRs 0011 and 0018: a task gains `due_time`, a 24-hour wall-clock time `HH:MM` with no zone, and `reminders`, a list of at most two presets (Calendar's Alert and Second alert). Like the due date, the time floats: it means 14:30 wherever the owner is, so a Mac that travels to another zone fires at 14:30 local time there and never shifts the task, and the server judges it in the owner's time zone, which the app already keeps current (ADR 0018); an instant was rejected because a task due "Friday 14:30" must not become 10:30 when the owner flies. A time needs a date (`due_time_invalid` otherwise, and for any other text than `HH:MM` from 00:00 to 23:59). Reminders come from Calendar's ready-made lists and nothing else: a task with a time takes `at_time`, `5_minutes_before`, `10_minutes_before`, `15_minutes_before`, `30_minutes_before`, `1_hour_before`, `2_hours_before`, `1_day_before`, `2_days_before`; a task with a date and no time takes the all-day ones, `on_the_day_at_9`, `1_day_before_at_9`, `2_days_before_at_9` and `1_week_before_at_9`, all at 09:00 local time. A list longer than two is a bad request before anything else is read, a preset of the other kind or a reminder on an undated task is `reminders_invalid`, a repeated preset counts once, and the list is answered distinct in the order above. Reminders hang on the due: clearing the due date clears the time and the reminders, and a patch that adds or removes the time without naming `reminders` clears them, because no preset fits both kinds; moving the date or the time keeps them, since they are relative. A timed task is overdue once its minute has passed in the owner's zone (due before today, or due today at a time earlier than now); an untimed task keeps ADR 0011's rule. The next occurrence of a recurring task (ADR 0132) carries the time and the reminders, and a move carries both. Project store schema version 7, after ADR 0132's version 6, adds `tasks.due_time TEXT` and `tasks.reminders TEXT NOT NULL DEFAULT '[]'` (a JSON array); nothing changes in D1. The server never fires a reminder: each device schedules its own from the synced tasks (ADR 0144). A change to either field is a history `updated` line with the new fields `due_time` and `reminders`, which the app's history decoder learns in the same release.

## Wire contract

```jsonc
// on every task the owner API returns (add, update, complete, reopen, move, the change feed)
"due_date": "2026-12-04", "due_time": "14:30", "reminders": ["15_minutes_before", "1_day_before"]
"due_date": "2026-12-04", "due_time": null,    "reminders": ["on_the_day_at_9"]
"due_date": null,         "due_time": null,    "reminders": []

// POST /owner/projects/{project}/tasks        each draft may carry "due_time" (absent means null) and "reminders" (absent means [])
// PATCH /owner/projects/{project}/tasks/{n}   "due_time": "HH:MM" sets, null clears, absent leaves; "reminders": a list sets ([] clears), absent leaves
// MCP add (each task) and update: the same fields and shapes; show and list print "due 2026-12-04 14:30" and the reminders
// 400 invalid_request when a preset is not one of the thirteen names or the list holds more than two
// 422 { "error": "rule_violated", "issue": "due_time_invalid" | "reminders_invalid", "index": null | <draft index> }
// history fields gain "due_time" and "reminders"
```
