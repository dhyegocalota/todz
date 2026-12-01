# Plan: Due times and reminders

**Spec:** spec.md
**Tier:** 🔴
**Seam:** `dueWindowOf` and the task rules in `libs/core`, the project store schema, `taskJson` and the add and update schemas shared by MCP and the owner API; on the Mac, `TaskRecord`, `TaskPatch`, the board's patch application, the ribbon coordinator and the notch presence
**Assumptions (decided, owner can override):**
- The time and the reminders live in the project store's SQLite, not D1 (tasks live there).
- The Mac reconciles reminders from the board it already holds; no new route or feed.

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 | `libs/types/src/**`, `libs/core/src/**`, `apps/api/src/**`, `apps/api/test/**` | lead |
| G2 | `apps/macos/TodzKit/Sources/TodzKit/{WallTime,ReminderPreset,Reminder*,TaskRecord,OwnerModels,TaskPatch,TaskDraft,TaskWriteField,TaskBoard,RibbonContent,AppModel+Reminders,AppModel+Tasks}.swift`, their tests, `apps/macos/Todz/AppDelegate+Reminders.swift`, `apps/macos/Todz/Reminders/**` | lead |
| G3 | `apps/macos/Todz/MainWindow/**`, `apps/macos/Todz/MenuBar/**` (except the ribbon image), `apps/macos/TodzWidgets/**`, `apps/macos/Copy/**`, `apps/macos/TodzKit/Sources/TodzKit/{DueText,WidgetSnapshotTask,MenuBarRowMeta}.swift` and their tests, the render tests | `developer` (sonnet), mac views |
| G4 | `apps/docs/**`, `tools/repository-shape/src/docs-*.ts`, `tools/repository-shape/src/*docs*.test.ts` | `developer` (sonnet), docs |

## Sequencing

ADR 0143 is pushed first. G2's model step (Step 4) lands before G3 starts, because G3 compiles against it. G1 and G4 run from the start. G2's reminder engine (Steps 5–7) runs beside G3. After `task-recurrence` and `notch-popover` merge, the lead merges `origin/main`, renumbers the schema to 7, extends the next occurrence and adds the notch peek (Step 8).

## Steps

### G1

- [ ] **Step 1:** red: `libs/core/src/due-time.test.ts` (time format, time needs a date, reminders kind, count, distinct order) and the cascade in `update-task.test.ts` and `add-tasks.test.ts`, then the enums, constants, `due-time.ts` and the use cases.
- [ ] **Step 2:** red: time-aware overdue in `calendar-date.test.ts`, `list-tasks.test.ts`, `next-task.test.ts`, `due-now.test.ts`, then `dueWindowOf` and its callers.
- [ ] **Step 3:** red: `project-schema.test.ts` (the new version, the store round trip), owner routes (add, update, cascade, invalid shape and rule, change feed), MCP `add`, `update`, `show`, `list` with the fields, overdue at a minute in the owner's zone; then the migration, `SqliteTaskStore`, `owner-json`, schemas, MCP copy and format, and the wall-clock time in the owner's zone.

### G2

- [ ] **Step 4:** red: `OwnerCodingTests` decode and encode `due_time` and `reminders`, `TaskPatchTests` for the two new cases, `TaskBoardTests` for the local cascade; then `WallTime`, `ReminderPreset`, the fields and the patch application.
- [ ] **Step 5:** red: `ReminderMomentTests` (each preset, DST forward and back in `America/New_York` and `Europe/Berlin`, a zone change, all-day at 09:00), `ReminderPlanTests` (open tasks only, visible workspaces only, past moments skipped, soonest 48), `ReminderReconcileTests` (add, update, remove, keep, no duplicates, snooze removed with its task); then the types.
- [ ] **Step 6:** red: `ReminderAnnouncerTests` with an injected clock and pause (announces at the moment, skips when quiet, never replays, catches up within 5 minutes after a wake, cancels on a board change), `RibbonContentTests` for the reminder case; then the announcer and the ribbon case.
- [ ] **Step 7:** the notification center adapter, the Done and Snooze actions, permission at the first reminder set in the app, the app delegate wiring.
- [ ] **Step 8:** after `origin/main` has `task-recurrence` and `notch-popover`: renumber the migration, red test that the next occurrence carries the time and the reminders, red `NotchPresenceTests` for the reminder peek, then both.

### G3

- [ ] **Step 9:** red: `DueTextTests` ("Today 14:30", "Tomorrow 09:00", "Fri 5 Dec 14:30", locale-aware), `MenuBarRowMetaTests` and `WidgetSnapshotTaskTests` for the time and time-aware overdue; then `DueText`, the meta and the snapshot.
- [ ] **Step 10:** the time chip and the bell chip in the task's fields, the context menu entries, the row, popover and widget labels, the copy in ten locales, and the offscreen renders.

### G4

- [ ] **Step 11:** docs pages `due-times-and-reminders` in ten languages, the navigation, the `update` and `add` rows of `mcp-tools` in ten languages, and the shape and Playwright lists that name the pages.

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 3 | A project store fails to wake on the new schema | `project-schema.test.ts` red; production 500s on every task call | Revert the Worker; the version adds a nullable column and a defaulted one, the old Worker ignores them |
| 3 | An old app breaks on the new keys | `mac-app-0-2-8-compatibility.test.ts` red | Revert; the keys are additive |
| 4 | The history panel of an older app fails on `due_time` | known and accepted, as for ADR 0132's `recurrence` | none needed: only that panel |
| 5 | A reconcile duplicates or leaks a reminder | `ReminderReconcileTests` red | Revert the app release; pending requests are removed by identifier at the next launch |
| 6 | The ribbon shows during Focus | `ReminderAnnouncerTests` quiet case red | Revert the app release |

**Steps with no backout:** Step 3 once deployed: the schema version cannot be rolled back, but its columns are ignored by the previous Worker.

## Z. Prove and ship

- [ ] **Tester briefing:** a developer wrote `tester-briefing.md`.
- [ ] **Tester run:** a fresh `tester` sub-agent executed `test-plan.md` and ticked every box with evidence.
- [ ] **Reviewer:** a fresh `reviewer` sub-agent returned a verdict; refutation of the three riskiest claims is recorded in `test-plan.md`.
- [ ] **/check-ui:** the offscreen renders attached (never the live app).
- [ ] **/open-pr:** gates passed, learnings sweep stated, PR opened.
