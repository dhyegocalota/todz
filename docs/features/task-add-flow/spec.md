# Task add flow

**Status:** Shipped 2026-12-01
**Tier:** 🟡 (app-side logic over the owner API; no schema, no server change; a destination memory and a two-step move that deletes a source)
**Owner approval:** approved 2026-12-01 in the v1.3 list the owner approved on 2026-12-01 (loop PROMPT.md, v1.3 NOW), items 2, 3 and 7
**ADRs:** [0137](../../adr/0137-adding-a-task-asks-for-its-workspace-and-project-when-several-workspaces-are-visible-and-remembers-the-answer-per-surface.md), [0138](../../adr/0138-several-lines-in-quick-add-become-several-tasks-after-a-preview.md), [0139](../../adr/0139-a-task-moves-to-another-project-from-the-app-through-the-owner-move-route-between-the-projects-of-the-visible-workspaces.md)
**Not changing:** the server, the owner API, the MCP tools, the outbox format, the lock rules of [0128](../../adr/0128-a-click-switches-adding-is-explicit-and-a-locked-session-keeps-the-set-it-locked-with.md), the notes and expanded task of the `task-notes` lane, the visual system of the `ui-comfort` lane

## Problem

With several workspaces the app adds every new task to the Inbox of the current workspace, a list of tasks cannot be added at once, and a task cannot leave its project.

## Goals

- Item 2: with more than one visible workspace, Return on a new title opens a destination step "Workspace › Project", preselected with the last destination confirmed on that surface (menu bar and app remember separately, across launches, in the App Group defaults); a second Return adds. Arrow keys move, typing filters, Escape goes back. One visible workspace skips the step. A remembered destination that is not visible is never shown or used.
- Item 7: several non-empty lines become one task each, after trimming list markers, behind a preview "Add N tasks", then the same destination step.
- Item 3, move: "Move to…" in the context menu and in the expanded task, and dragging a task onto a sidebar project, across workspaces when both are visible.
- Item 3, recurrence: set daily, weekdays, weekly on chosen days, monthly or every N days from the expanded task and the context menu, with a recurrence glyph on the row, against the wire contract of ADR 0132 (see Open questions).

## Non-goals

- The server move route itself (the `task-recurrence` lane adds it, ADR 0133) and one request for a whole list.
- Reordering by drag (it keeps its own gesture).

## Design

### Data flow

```mermaid
flowchart LR
  Field[Add field] -->|Return| Split[AddLines splits and trims]
  Split -->|several lines| Preview[Preview: Add N tasks]
  Split -->|one line| Choice
  Preview -->|Return| Choice{More than one visible workspace?}
  Choice -->|no| Add[AppModel.addTasks]
  Choice -->|yes| Step[Destination step, preselected from memory]
  Step -->|Return| Add
  Step -->|remember| Memory[(App Group defaults)]
  Add --> Outbox[One outbox change per line]
```

### Interfaces

- `AddLines.titles(of:)` splits and trims (a single line keeps its characters).
- `AddSurface` (menu bar, main window), `AddDestinationMemory` (App Group defaults), `DestinationOption` (workspace name, project name, project identifier), `DestinationList` (filter and keyboard movement), `AddPreview` (when the inline confirm strip shows, and its five-line preview).
- `AppModel.destinationOptions`, `AppModel.choosesAddDestination`, `AppModel.addDestination(for:fallback:)`, `AppModel.rememberAddDestination(_:for:)`, `AppModel.addTasks(titles:projectIdentifier:dueDate:selection:)`.
- `AppModel.moveTargets(of:)`, `AppModel.move(task:toProject:)` over `OwnerAPI.moveTask`; `TaskTransfer` encodes a task key for dragging.
- `TaskRecurrence` and `RecurrenceWeekday` (the wire contract of ADR 0132), `RecurrenceChoice` (the editor's kinds), `AppModel.updateRecurrence(task:recurrence:)`; a completion's `next_occurrence` is placed on the board at once.

### Failure handling

- A refused title (too long) stops a list before anything is added and shows the issue under the field.
- A list longer than the server's batch of 50 is refused whole with its own message.
- A move that cannot reach the server fails with the usual banner and the task stays where it was; edits still waiting for the task follow it to its new project.
- The destination step closes when the visible projects change (the lock returning), so a hidden project is never confirmed.
- A remembered destination whose project vanished falls back to the surface's own destination.

## Open questions → answers

| Question | Options | Owner's answer | Date |
|----------|---------|----------------|------|
| Which markers does a list trim, and does `[x]` create a done task? | trim `-`, `*`, `+`, `1.`, `1)`, `[ ]`; `[x]` done or open | The loop's call (ADR 0138): all of them plus `•` and `[x]`, always open | 2026-12-01 |
| Does a bulk add send one request? | one request, or one outbox change per line | The loop's call (ADR 0138): one outbox change per line, one request is v1.4 | 2026-12-01 |
| How does the app move a task? | compose add and delete in the app, or the owner move route | The loop's call (ADR 0139): the route of ADR 0133, so the server deploys before the Mac release | 2026-12-01 |
| The recurrence wire contract | wait for ADR 0132 on `origin/feat/task-recurrence` | Coded against that contract, read from that branch; absent field means not recurring | 2026-12-01 |

## Test strategy summary

Swift Testing in `apps/macos/TodzKit` for line splitting, the destination list and memory with the lock filter, bulk adds, move and its failures; the String Catalog test for the ten locales; an app build as `scripts/verify.sh` builds it; offscreen renders for the destination step, the preview, the Move menu and the glyph.
