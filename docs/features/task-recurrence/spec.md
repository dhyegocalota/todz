# Recurring tasks, moves across workspaces and bulk add on the server

**Status:** Shipped 2026-12-01
**Tier:** 🔴
**Owner approval:** approved 2026-12-01 in the v1.3 list the owner approved on 2026-12-01 (loop PROMPT.md, v1.3 NOW), item 3 ("também tenho que poder mover de projetos uma task; e fazê-la ser recorrente") and item 7 (bulk add parity)
**ADRs:** [0132](../../adr/0132-a-recurring-task-completes-into-its-next-occurrence-and-the-recurrence-travels-with-the-open-one.md), [0133](../../adr/0133-an-owner-or-a-selection-moves-a-task-across-workspaces-and-the-app-moves-through-its-own-route.md)
**Not changing:** the Mac app (the `task-add-flow` lane codes against ADR 0132), a project grant's reach, the add-then-delete order of a move, the fair-use limits, the D1 directory

## Problem

A task cannot repeat: a daily or weekly chore has to be added again by hand after every completion, by the owner or by an agent. The app is about to move tasks across projects and across workspaces, but the owner API has no move route and the MCP `move` stops at the source's workspace. The app's quick add will send many lines at once, and nobody has checked the owner API takes them in one request.

## Goals

- A task carries an optional recurrence: daily, weekdays, weekly on chosen days, monthly on a day, every N days.
- Completing a recurring task completes it and creates the next occurrence in the same project with the next due date, in one transaction.
- Reopening (the app's undo, or an agent's `reopen`) never leaves two open occurrences.
- Agents set, change and read the recurrence with the same `add`, `update`, `show` and `list` they already use (agentic-first parity); the owner API and its change feed carry the same field.
- The owner API moves a task to any project of the owner; the MCP `move` of an owner grant or a selection crosses workspaces; a project grant keeps its workspace. A move keeps notes, due date and an open task's recurrence.
- Bulk add parity is pinned on the owner API.
- docs.todz.app explains recurring tasks, moving tasks, Markdown notes and adding many tasks, in all ten languages.

## Non-goals

- The app's recurrence editor, row glyph, Move to… menu, drag and quick add (lane `task-add-flow`).
- Recurrence by the hour, end dates, counts, "the last Friday of the month", skipping an occurrence.
- A move that keeps the task number.

## Design

### Data flow

```mermaid
flowchart LR
  App[Mac app] -- "POST …/tasks/complete" --> Worker
  Agent[MCP client] -- "done T-4" --> Worker
  Worker -- "completeTasks(today in owner's zone)" --> Store[(Project store DO)]
  Store -- "T-4 done, recurrence off; T-9 created, due next, recurrence on" --> Store
  Store -- "changed" --> App
  App -- "POST …/tasks/{n}/move {destination}" --> Worker
  Worker -- "add under move:key (recurrence kept)" --> Destination[(Destination DO)]
  Worker -- "delete source" --> Store
```

### Interfaces

The wire contract is ADR 0132's; the move route is ADR 0133's.

- `libs/types`: `RecurrenceKind`, `Weekday`, `TaskField.Recurrence`, `RuleIssue.RecurrenceInvalid`, `RECURRENCE_INTERVAL_MAX`, `MONTH_DAY_MAX`.
- `libs/core`: `Recurrence` on `Task`, `TaskDraft` and `TaskPatch`; `normalizeRecurrence`; `nextDueDate({ recurrence, dueDate, today })`; `completeTasks` takes `today` and creates the occurrence; `reopenTasks` takes it back when untouched.
- `apps/api`: project store schema version 6; `recurrence` in `taskJson`, the add drafts, the update patch and the MCP text; `next_occurrence` on each completion; `OwnerRoute.MoveTask`; `move` resolves its destination through the grant's own reach.

### Failure handling

- A broken range answers `recurrence_invalid` (422 on the owner API, the rule sentence on MCP) and writes nothing.
- An unknown kind or weekday is a schema failure: `400 invalid_request`, or the MCP argument error.
- A stored recurrence that does not parse throws like any corrupt column.
- A move to a destination the caller cannot reach answers exactly like an unknown project.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Field on add/update or a dedicated tool? | field; `repeat` tool | field (the loop's call, ADR 0132) | 2026-12-01 |
| Next date from the due date or the completion day? | due date; completion day; later of both | the later of both, strictly after (the loop's call, ADR 0132) | 2026-12-01 |
| Without a due date? | refuse; from today | from today (the loop's call, ADR 0132) | 2026-12-01 |
| Month end? | clamp and drift; clamp and keep the day | clamp, keep the stored day (the loop's call, ADR 0132) | 2026-12-01 |
| Undo? | leave the occurrence; take it back when untouched | take it back when untouched (the loop's call, ADR 0132) | 2026-12-01 |
| Cross-workspace move over MCP? | owner only; owner and selection; nobody | owner and selection, project grant stays (the loop's call, ADR 0133) | 2026-12-01 |
| Arrival note across workspaces? | name the project; a neutral line; no note | no note (the loop's call, ADR 0133) | 2026-12-01 |

## Test strategy summary

Red-first Vitest: the next-date rules and the occurrence lifecycle in `libs/core`; the schema migration, the owner routes (add, update, complete, reopen, move, bulk add) and the MCP tools (`add`, `update`, `done`, `reopen`, `show`, `list`, `move` across workspaces and its refusals) in `apps/api`; the docs navigation and MCP reference in `tools/repository-shape`; the docs pages in Playwright.
