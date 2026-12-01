# Tester briefing: Task add flow

Written by the developer when its steps are done. The developer does not run `test-plan.md` and does not declare the feature works.

## What changed

- `apps/macos/TodzKit` — `AddLines`, `AddFieldSubmission`, `AddFlowStage`, `AddPreview`, `DestinationOption`, `DestinationList`, `AddDestinationMemory`, `AddSurface`, `TaskTransfer`, `TaskRecurrence`, `RecurrenceWeekday`, `RecurrenceChoice`, `AppModel+AddFlow`, `AppModel+Move`, `addTasks` and `updateRecurrence` in `AppModel+Tasks`, `OwnerAPI.moveTask`, the recurrence field on tasks, patches, completions and history.
- `apps/macos/Todz/Shared` — `AddTaskField` (preview and destination step in the one field), `AddFlow`, `AddFlowPanel`, `TaskMoveMenu`, `TaskRepeatMenu`, `TaskDropTarget`, `RecurrenceGlyph`.
- `apps/macos/Todz/MainWindow` — Move to… and Repeat in the row context menu, a Repeat row and the Move to… control in the inspector, the repeat glyph on rows, the drop targets on the sidebar's Inbox and projects; `TaskMenuItems` gets the same two menus.
- `apps/macos/Copy` — `AddFlowCopy`, `RecurrenceCopy`, and 21 new catalog keys in all ten locales.
- `docs` — ADRs 0137, 0138, 0139 and this feature folder.

## How to run

```bash
swift test --package-path apps/macos/TodzKit
pnpm --filter @todz/repository-shape exec vitest run src/mac-catalog.test.ts
bash scripts/verify-macos.sh
```

The app is never launched on screen. Visual proof is the offscreen renderer; the renders are attached to the pull request.

## Red today, green after

| Test | Red before the change because | Green after because |
|------|--------------------------------|---------------------|
| `AddLinesTests` | the stub returned no titles | lines are split and one marker trimmed |
| `DestinationListTests`, `AddDestinationMemoryTests` | stubs showed nothing and remembered nothing | filtering, wrapping arrows and the per-surface memory work |
| `AppModelTests+AddFlow` | the stub offered no options | options are the visible projects only; a list is queued one change per line or refused whole |
| `AppModelTests+Move` | the stub sent nothing | one `moveTask` request, the source forgotten, the arrival placed |
| `TaskRecurrenceTests`, `AppModelTests+Recurrence`, `RecurrenceChoiceTests` | stubbed coding and no-op model | the wire contract of ADR 0132 and the model |

## Hypotheses to attack

1. Hypothesis: a remembered project that the lock hides is never offered or used. Break it by: lock with two of three workspaces kept, remember a project of the third, read `destinationOptions` and `addDestination`.
2. Hypothesis: a list with one refused line adds nothing. Break it by: three lines, the middle one over the title limit, check the outbox and the issue.
3. Hypothesis: a move never loses a task. Break it by: fail the move offline, retry, and fail it with `notFound`; check both boards.
4. Hypothesis: a pasted list reaches the field with its line breaks (a probe of a one-line `TextField` kept them). Break it by: paste a list in the real field; this needs the owner's hands.
5. Hypothesis: dragging a task row onto a sidebar project moves it. Break it by: drag with the manual-order `onMove` active; not provable offscreen.

## Known gaps

- Dragging, the keyboard of the step and the Move to… dropdown cannot be driven offscreen; their logic is unit tested.
- The move needs the owner move route of ADR 0133 (the `task-recurrence` lane); against a server without it the app answers "project gone". Deploy the server first.
- A list is one request per line; one request for the whole list is a v1.4 item.
