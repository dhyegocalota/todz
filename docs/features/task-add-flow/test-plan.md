# Test plan: Task add flow

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [ ] `AddLinesTests` — input: "- one\n2. two\n\n[ ] three"; expected: ["one", "two", "three"]
- [ ] Confirmed it fails for the right reason: the red commit `98d18167` ran the suite with an empty stub, and each assertion printed `AddLines.titles(of: …) → []`.

## Unit

- [ ] `AddLinesTests` — input: "1. Intro" (one line); expected: ["1. Intro"] (a single line keeps its characters)
- [ ] `AddLinesTests` — input: "  * a \r\n+ b\n1) c\n• d\n- [x] e\n[X] f\n12. g\n- [ ] h"; expected: ["a","b","c","d","e","f","g","h"]
- [ ] `AddLinesTests` — input: "-5 degrees\n1.5 litres\n*bold*"; expected: unchanged (a marker glued to its text is part of the title)
- [ ] `AddLinesTests` — input: "\n  \n"; expected: []
- [ ] `AddFieldSubmissionTests` — 51 lines; expected: `.refused(.batchTooLarge)`; 50 lines; expected: accepted
- [ ] `AddFieldSubmissionTests` — three lines, the middle over the title limit; expected: `.refused(.titleTooLong)`
- [ ] `DestinationListTests` — filter "pla"; expected: only "Acme › Plan"; "BETA in"; expected: only "Beta › Inbox"; a query nothing matches; expected: no highlight
- [ ] `DestinationListTests` — arrows from the first option up and from the last down; expected: wrap at both ends, within the filtered options
- [ ] `AddDestinationMemoryTests` — each surface remembers its own project, survives a new instance on the same defaults, `forget` clears both
- [ ] `AppModelTests+AddFlow` — three workspaces visible; expected: five options in workspace then project order; one workspace; expected: no step
- [ ] `AppModelTests+AddFlow` — lock on with two of three workspaces kept and a hidden project remembered; expected: not listed, not preselected, not stored
- [ ] `AppModelTests+AddFlow` — three titles; expected: three requests in order with keys `key-1` to `key-3`; one title over the limit among three; expected: no change queued and the issue raised
- [ ] `AppModelTests+AddFlow` — sign out; expected: no surface remembers a destination
- [ ] `AddFlowStageTests`, `AddPreviewTests` — stages for 1 and 3 titles with and without a choice; the first eight titles and the rest counted
- [ ] `AppModelTests+Move` — task moved across visible workspaces; expected: one `moveTask` request, the source gone from its board, the arrival on the destination's board and the source no longer selected
- [ ] `AppModelTests+Move` — done task with notes and a due date; expected: the arrival keeps all three
- [ ] `AppModelTests+Move` — an edit still waiting for the source; expected: it follows the arrival's key and shows on the arrival
- [ ] `AppModelTests+Move` — same project, hidden destination, unknown task; expected: no request (a hidden destination also raises the workspace-gone banner)
- [ ] `AppModelTests+Move` — offline, then a retry; expected: the task stays until the retry succeeds; `notFound`; expected: the project-gone banner
- [ ] `OwnerAPITests` — `moveTask`; expected: `POST …/tasks/3/move` with `{"destination": …}` and the arrival unwrapped
- [ ] `TaskTransferTests` — round trip of a task key, project ids with colons, and foreign strings; expected: the key, and nil
- [ ] `TaskRecurrenceTests` — the five kinds both ways against the wire contract, unknown kind and weekday refused, ranges checked, an absent or null field is not recurring, a history line can name `recurrence`, a completion carries `next_occurrence`
- [ ] `AppModelTests+Recurrence` — set, show at once while waiting, clear, out of range refused before queuing, completing shows the next occurrence at once
- [ ] `RecurrenceChoiceTests` — every rule maps to its choice, choices start valid from a reference date, weekly days toggle Monday-first and the last day stays

## E2E (Playwright specs)

None: the Mac app has no browser surface.

## Prove it for real — offscreen renderer

- [ ] Destination step, English light and dark, Arabic and Japanese: the list, the preselected row, the highlight, right-to-left order.
- [ ] "Add 5 tasks" preview, and "Adicionar 11 tarefas" with "e mais 3".
- [ ] The inspector's Project row with Move to… and the Repeat row, English and Portuguese.
- [ ] Recurrence editor weekly (English, German) and every N days; the repeat glyph on rows.
- [ ] Screenshots under `.pr-media/`, attached to the pull request.

## Edge cases found during execution

Empty on purpose.

## Adversarial review

- [ ] Claim 1: a hidden workspace never reaches the step or the memory — attack: lock with two of three workspaces kept, a remembered project in the third, then remember it; result: _
- [ ] Claim 2: a list with a refused line adds nothing — attack: 3 lines, the middle one over the limit, and 51 lines; result: _
- [ ] Claim 3: a move never loses an edit — attack: a waiting due date, then move; result: _

## Coverage honesty

- Drag onto the sidebar, the keyboard of the step, a pasted list reaching the one-line field with its breaks (a probe showed `TextField` keeps them) and the Move to… dropdown cannot be driven: the app is never launched on screen. The logic behind them is unit tested; the owner's hands are the proof of the gesture.
- A move whose answer is lost while the server already moved the task meets "not found" on the retry and says the project is gone; the next pull shows the truth. A v1.4 item.
