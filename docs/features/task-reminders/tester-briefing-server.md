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
