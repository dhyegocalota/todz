# Test plan: Recurring tasks, moves across workspaces and bulk add on the server

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [ ] `libs/core/src/recurrence.test.ts` — committed alone before `recurrence.ts`; red with `nextDueDate is not implemented`.
- [ ] `libs/core/src/complete-tasks.test.ts` occurrence cases — committed alone; red because no occurrence is created.
- [ ] `apps/api/test/task-recurrence.test.ts` — committed alone; red because the owner API ignores `recurrence`.
- [ ] `apps/api/test/move-across-workspaces.test.ts` — committed alone; red with 404 on the move route and `projectNotInWorkspace` on MCP.

## Unit

- [ ] Daily, due 2026-12-01, today 2026-12-01 — next 2026-12-02.
- [ ] Weekdays, due Friday 2026-12-04 — next Monday 2026-12-07.
- [ ] Weekly `["thursday","monday"]`, due Monday 2026-11-30 — next Thursday 2026-12-03; stored as `["monday","thursday"]`.
- [ ] Monthly day 31, due 2026-01-31 — next 2026-02-28; due 2026-02-28 — next 2026-03-31.
- [ ] Monthly day 29, due 2028-01-29 — next 2028-02-29 (leap year).
- [ ] Every 3 days, due 2026-12-01, today 2026-12-05 (overdue) — next 2026-12-08.
- [ ] Daily, undated, today 2026-12-01 — next 2026-12-02.
- [ ] Daily, due 2026-12-10 (early), today 2026-12-01 — next 2026-12-11.
- [ ] Edge: weekly with `[]`, monthly day 0 and 32, interval 0 and 366, interval 1.5 — `recurrence_invalid`.
- [ ] Complete a recurring task — it is done with no recurrence and `nextOccurrenceNumber` set; one new open task with the same title, notes and recurrence, the next due date, right after it in the order.
- [ ] Complete it again (replay) — `alreadyDone`, no second occurrence.
- [ ] Reopen it while the occurrence is untouched — the occurrence is a tombstone, the task is open with its recurrence back.
- [ ] Reopen it after the occurrence was edited — the occurrence stays, the task reopens with no recurrence; completing it again creates nothing.
- [ ] Update `recurrence` to null — cleared, history `updated` with `recurrence`.

## Integration (Vitest in the Workers pool)

- [ ] Schema version 6 adds the two nullable columns to a version 5 store with tasks — old rows read with `recurrence: null`.
- [ ] Owner add with `recurrence` — 201, the task JSON carries it.
- [ ] Owner add with `{"kind":"yearly"}` — 400 `invalid_request`; with weekly `[]` — 422 `recurrence_invalid` index 0.
- [ ] Owner complete of a recurring task — `next_occurrence` is the created task; the change feed lists both.
- [ ] Owner reopen — the feed lists the occurrence in `deleted_numbers`.
- [ ] Owner bulk add of 50 drafts — 201 with 50 tasks; 51 — 422 `batch_too_large`; 50 over the open-task cap — 409 and nothing added.
- [ ] Owner move to a project of another workspace of the same owner — 200, arrived with notes, due date and recurrence; source gone.
- [ ] Owner move to another owner's project — 404 `not_found`; to the source itself — 404.
- [ ] MCP `add`, `update`, `show`, `list`, `done` with recurrence — the text names the recurrence and the next occurrence.
- [ ] MCP owner `move` across workspaces — moved; the arrival's created line carries no note.
- [ ] MCP selection `move` across two covered workspaces — moved; to an uncovered one — not found.
- [ ] MCP project grant `move` to another workspace — `projectNotInWorkspace`.

## E2E (Playwright specs)

- [ ] `apps/docs/e2e/pages.spec.ts` — the four new pages show their titles and the sidebar lists them in order.

## Prove it for real — Playwright MCP

- [ ] Not applicable to the server; the docs pages are proven by the Playwright spec above and the shape tests.

## Adversarial review

Reviewer (fresh, 2026-12-01) refuted "reopen never leaves two open occurrences" twice: an edited occurrence leaves the reopened task open beside it without a repeat (the docs now say "two repeating copies"), and a recurrence set by hand on a done task kept the stale link (fixed in 5a8c46f3). It held the next-date rules (month end, leap day, overdue, early, undated) and the owner and coverage checks of both moves. It also found the arrival note "Moved from another workspace" hinted at a hidden workspace (fixed: no note), the tombstone kept the recurrence (fixed), and the undo refused at the open-task cap (fixed).

- [ ] A selection that covers one workspace tries to move into another — refused as unknown.
- [ ] A forged `next_occurrence_number` cannot be set from outside — no input carries it.
- [ ] A recurrence spawns only in the project of the completed task.
