# Plan: Task add flow

**Spec:** spec.md
**Tier:** 🟡
**Seam:** `AddTaskField` (the one add field of the window and the popover), `AppModel+Destinations`, `AppModel+Tasks`, the task row context menu and the sidebar project row
**Assumptions (decided, owner can override):**
- The app moves through the owner move route of ADR 0133 (ADR 0139); the server is deployed before the Mac release.
- Multi-line text arrives by paste or Shift-Return in the one-line add field (ADR 0138).

## File map

| Group | Paths owned | Developer sub-agent |
|-------|-------------|---------------------|
| G1 | `TodzKit` sources and tests for lines, destination, memory, bulk add, move | lead |
| G2 | `Todz/Shared/AddTaskField.swift` and new add-step views, `Copy/`, `Localizable.xcstrings` | lead |
| G3 | `Todz` task row, context menu, sidebar drop, move menu | lead |
| G4 | recurrence decoding, editor and row glyph | lead, after ADR 0132 |

## Sequencing

G1 first (red then green), then G2, G3, then G4 when the contract exists.

## Steps

### G1

- [x] **Step 1:** failing tests for `AddLines`, then `AddLines`.
- [x] **Step 2:** failing tests for the destination list, the memory and the lock filter, then `AddSurface`, `AddDestinationMemory`, `DestinationOption`, `DestinationList`, `AppModel` destination API.
- [x] **Step 3:** failing tests for `addTasks` (one outbox change per line, order, refusal stops all), then the implementation.
- [x] **Step 4:** failing tests for move targets, `move(task:toProject:)` through the owner route and `TaskTransfer`, then the implementation.

### G2

- [x] **Step 5:** the add field's preview and destination step, all ten locales.

### G3

- [x] **Step 6:** "Move to…" in the context menu, the Task menu and the expanded task, drag onto a sidebar project.

### G4

- [x] **Step 7:** recurrence decoding, encoding, editor, presets and glyph (ADR 0132 contract read from `origin/feat/task-recurrence`).

## Failure modes

| Step | What breaks | How I notice (the concrete signal) | How I back out |
|------|-------------|------------------------------------|----------------|
| 2 | a locked-away project shows in the step | the lock test lists it | filter on `visibleWorkspaces` |
| 4 | a retry leaves a copy in both projects | the retry test finds two tasks | the shared `move:` key makes the add idempotent |
| 5 | Return adds before the step shows | the step test sees an outbox change | gate on `choosesDestination` |

**Steps with no backout:** none.

## Z. Prove and ship

- [x] **Tester briefing:** a developer wrote `tester-briefing.md`.
- [ ] **Tester run:** a fresh `tester` sub-agent executed `test-plan.md` and ticked every box with evidence.
- [ ] **Reviewer:** a fresh `reviewer` sub-agent returned a verdict; refutation of the three riskiest claims is recorded in `test-plan.md`.
- [ ] **/check-ui:** offscreen renders attached (the app is never launched).
- [ ] **/open-pr:** gates passed, learnings sweep stated, PR opened.
