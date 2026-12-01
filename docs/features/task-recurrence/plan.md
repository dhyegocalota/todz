# Plan: Recurring tasks, moves across workspaces and bulk add on the server

**Spec:** spec.md
**Tier:** 🔴
**Seam:** `completeTasks` and `reopenTasks` in `libs/core`, the project store schema, `taskJson`, the add and update schemas shared by MCP and the owner API, `moveTask` and the owner route table
**Assumptions (decided, owner can override):**
- Recurrence lives in the project store's SQLite, not D1 (tasks live there).
- The occurrence is created by the store inside the completion's transaction, never by the Worker after it.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 | `libs/types/src/**`, `libs/core/src/**` | lead |
| G2 | `apps/api/src/**`, `apps/api/test/**` | lead |
| G3 | `apps/docs/**`, `tools/repository-shape/src/docs-*.ts`, `tools/repository-shape/src/*docs*.test.ts` | `developer` (sonnet) |

## Sequencing

G1 then G2 in order (G2 compiles against G1). G3 runs beside them from the start, against the ADR 0132 contract and the MCP field copy named in its brief.

## Steps

### G1

- [x] **Step 1:** red: `libs/core/src/recurrence.test.ts` for `normalizeRecurrence` and `nextDueDate` (each kind, month end, leap day, undated, overdue, early); then the enums, constants and `recurrence.ts`.
- [x] **Step 2:** red: `complete-tasks.test.ts` and `reopen-tasks.test.ts` for the occurrence lifecycle (created, placed, replay, untouched undo, touched undo, batch); `add-tasks.test.ts` and `update-task.test.ts` for the field; then the use cases.

### G2

- [x] **Step 3:** red: `project-schema.test.ts` version 6 and the store round trip; then the migration and `SqliteTaskStore`.
- [x] **Step 4:** red: owner routes (add with recurrence, update, complete answers `next_occurrence`, reopen takes it back, invalid shape and range, bulk add pin); then `owner-json`, schemas and `today` for the owner completion.
- [x] **Step 5:** red: MCP `add`, `update`, `done`, `show`, `list` with recurrence; then the arguments, copy and format.
- [x] **Step 6:** red: owner `move` route and MCP `move` across workspaces (owner, selection both covered, selection uncovered, project grant refused), recurrence and due date kept, no arrival note across workspaces; then the route, `moveTask` and the move tool.

### G3

- [x] **Step 7:** docs pages `recurring-tasks`, `move-tasks`, `markdown-notes`, `add-many-tasks` in ten languages, the navigation, `mcp-tools` in ten languages, and the shape and Playwright lists that name the pages.

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 3 | A project store fails to wake on the new schema | `project-schema.test.ts` red; production 500s on every task call | Revert the Worker; version 6 adds nullable columns only, the old Worker ignores them |
| 4 | An old app breaks on the new key | `mac-app-0-2-8-compatibility.test.ts` red | Revert; the key is additive |
| 2 | A completion duplicates an occurrence | `complete-tasks.test.ts` replay case red | Revert the Worker; delete the duplicates by hand |
| 6 | A selection moves outside its cover | `mcp-grant-scopes.test.ts` red | Revert the Worker |

**Steps with no backout:** Step 3 once deployed: schema version 6 cannot be rolled back, but its columns are nullable and ignored by the previous Worker.

## Z. Prove and ship

- [x] **Tester briefing:** a developer wrote `tester-briefing.md`.
- [ ] **Tester run:** a fresh `tester` sub-agent executed `test-plan.md` and ticked every box with evidence.
- [x] **Reviewer:** a fresh `reviewer` sub-agent returned a verdict; refutation of the three riskiest claims is recorded in `test-plan.md`.
- [ ] **/check-ui:** not applicable (no UI in this lane beyond the docs pages, proven by Playwright specs).
- [ ] **/open-pr:** gates passed, learnings sweep stated, PR opened.
