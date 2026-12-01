# Tester briefing: Recurring tasks, moves across workspaces and bulk add on the server

Written by the lead developer when the steps were done. The developer does not run `test-plan.md` and does not declare the feature works.

## What changed

- `libs/types/src/task.ts` — `RecurrenceKind`, `Weekday`, `TaskField.Recurrence`, `RuleIssue.RecurrenceInvalid`, `RECURRENCE_INTERVAL_MAX`, `MONTH_DAY_MAX`.
- `libs/core/src/recurrence.ts` — `normalizeRecurrence`, `nextDueDate`, `isSameRecurrence`.
- `libs/core/src/complete-tasks.ts` — completion takes `today` and creates the next occurrence right after the task.
- `libs/core/src/reopen-tasks.ts` — a reopen takes back the untouched occurrence.
- `libs/core/src/add-tasks.ts`, `update-task.ts` — the `recurrence` field; a recurrence change is a history line and drops an old occurrence link.
- `apps/api/src/project-schema.ts` — project store schema version 6 (`tasks.recurrence`, `tasks.next_occurrence_number`).
- `apps/api/src/sqlite-task-store.ts` — reads, writes and scrubs the two columns.
- `apps/api/src/recurrence-schema.ts` — the input shape shared by MCP and the owner API.
- `apps/api/src/owner-task-writes.ts` — recurrence on add and update, `next_occurrence` on complete, `POST /owner/projects/{project}/tasks/{n}/move`.
- `apps/api/src/mcp-server.ts`, `mcp-format.ts`, `mcp-copy.ts`, `mcp-tool-arguments.ts`, `move-task.ts`, `project-routing.ts` — the recurrence in MCP text, `move` across workspaces for owner grants and selections, no arrival note across workspaces.
- `apps/api/src/project-store.ts` — a reopen meets the open-task cap after it runs.
- `apps/docs/**` — four guides in ten languages, the MCP tools reference.

## How to run

```bash
pnpm install --frozen-lockfile
pnpm --filter @todz/core test:unit
pnpm --filter @todz/api test:unit
pnpm --filter @todz/repository-shape test:unit
pnpm --filter @todz/docs test:walk
```

Live walk: `pnpm --filter @todz/api dev`, sign in through the fake provider, then drive `POST /owner/projects/{id}/tasks` with a `recurrence`, `POST …/tasks/complete`, `POST …/tasks/reopen`, `POST …/tasks/{n}/move`, and an MCP client against `http://localhost:8787/mcp`.

## Red today, green after

| Test | Red before the change because | Green after because |
|------|--------------------------------|---------------------|
| `libs/core/src/recurrence.test.ts` (34 cases) at 7f8f842f | `nextDueDate is not implemented …` thrown by the stub | b9737568 implements the rules |
| `libs/core/src/task-occurrence.test.ts`, the recurrence cases of `add-tasks.test.ts` and `update-task.test.ts` at 29492f34 (16 red) | no occurrence created, recurrence dropped on add and update | a85bdf63 |
| `apps/api/test/task-recurrence.test.ts`, `move-across-workspaces.test.ts`, the move cases of `mcp-grant-scopes.test.ts`, `project-schema.test.ts` version 6 at 0a6ba226 (25 red) | schema 5, `recurrence` ignored, no move route (404), `projectNotInWorkspace` across workspaces | d99a7996 |
| Review findings at 53db94ff (5 red) | arrival note named another workspace, tombstone kept the recurrence, undo refused at the cap, a recurrence set on a done task kept the stale link | 5a8c46f3 |

Pins (green when they landed): the bulk add cases of `task-recurrence.test.ts`, "a task without recurrence creates nothing", "reopens without recurrence when the occurrence is gone", "a project grant still moves only inside its workspace", the order key fallback in `task-occurrence.test.ts`.

## Hypotheses to attack

1. Hypothesis: completing and reopening a recurring task any number of times never leaves two repeating tasks. Break it by: complete, reopen, complete, edit the occurrence, reopen, complete, over MCP and the owner API in turn, then list open tasks.
2. Hypothesis: the next due date never lands on or before today. Break it by: an overdue weekly task, a monthly day 31 in February and in a leap year, an undated task, a task due far ahead.
3. Hypothesis: a move never crosses owners and a selection never moves outside its cover. Break it by: an owner route move to another owner's project id, a selection token with one workspace moving to another, a project token naming a project of another workspace.
4. Hypothesis: a task moved across workspaces shows nothing about its source in the destination's history. Break it by: `history` and `show` on the arrival, and the owner API history route.
5. Hypothesis: an older Mac (0.2.9) keeps syncing. Break it by: the change feed of a project with recurring tasks decoded by `TodzKit` as shipped; only the history of a task whose recurrence changed fails, as ADR 0132 accepts.
6. Hypothesis: the docs pages render in every language with their titles in the sidebar. Break it by: the docs Playwright suite at 1280 and 375.

## Known gaps

- The open-task cap is not re-checked when a completion creates an occurrence: the count stays the same, so none is needed.
- The bytes of an occurrence's copied notes are not charged to stored bytes; the daily write cap bounds how often it happens (v1.4 list).
- The app's history decoder must learn `recurrence` (lane `task-add-flow`).
- The "In the app" sections of the docs describe the Mac work of lanes `task-add-flow` and `task-notes`.
