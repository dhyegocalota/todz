# Test plan: Task add flow

Every checkbox states the input and the exact expected outcome. A ticked box carries evidence after ` — evidence: ` (commit hash, log path, counts, screenshot path).

## The failing test first

- [ ] `AddLinesTests` — input: "- one\n2. two\n\n[ ] three"; expected: ["one", "two", "three"]
- [ ] Confirmed it fails for the right reason: the stub throws `AddLines.titles is not implemented`.

## Unit

- [ ] `AddLinesTests` — input: "1. Intro" (one line); expected: ["1. Intro"] (a single line keeps its characters)
- [ ] `AddLinesTests` — input: "  * a \r\n+ b\n1) c\n• d\n- [x] e\n[X] f"; expected: ["a","b","c","d","e","f"]
- [ ] `AddLinesTests` — input: "\n  \n"; expected: []
- [ ] `AddDestinationTests` — two visible workspaces; expected: options "A › Inbox", "A › Plan", "B › Inbox", in workspace then project order
- [ ] `AddDestinationTests` — filter "pla"; expected: only "A › Plan"; filter "b in"; expected: only "B › Inbox"
- [ ] `AddDestinationTests` — memory per surface: confirming B › Inbox on the menu bar; expected: the menu bar preselects B › Inbox, the main window still its own destination
- [ ] `AddDestinationTests` — lock on, B kept hidden, memory holds a B project; expected: not listed, not preselected, the fallback is preselected
- [ ] `AddDestinationTests` — one visible workspace; expected: `choosesDestination` is false
- [ ] `AddDestinationTests` — arrow movement wraps at both ends
- [ ] `AppModelTests+AddTasks` — three titles to a project; expected: three outbox changes in order with distinct keys, one request each
- [ ] `AppModelTests+AddTasks` — one title over the limit among three; expected: nothing enqueued and the issue is raised
- [ ] `AppModelTests+Move` — open task moved across visible workspaces; expected: one `moveTask` request, the source gone from its board, the arrival on the destination's board
- [ ] `AppModelTests+Move` — done task with notes and a due date; expected: the arrival keeps all three
- [ ] `AppModelTests+Move` — same project, locked-away destination; expected: refused, no request
- [ ] `AppModelTests+Move` — the add fails offline; expected: nothing deleted, banner raised
- [ ] `TaskTransferTests` — round trip of a task key and a foreign string; expected: the key, and nil

## E2E (Playwright specs)

None: the Mac app has no browser surface.

## Prove it for real — offscreen renderer

- [ ] Destination step, light and dark, Arabic: the list, the preselected row, the highlight.
- [ ] "Add 5 tasks" preview with "and N more".
- [ ] Move to… menu with two workspaces.
- [ ] Recurrence editor and the row glyph (when step 7 lands).
- [ ] Screenshots under `.pr-media/`.

## Edge cases found during execution

Empty on purpose.

## Adversarial review

- [ ] Claim 1: a hidden workspace never reaches the step — attack: lock with two workspaces kept, remembered project in the hidden one; result: _
- [ ] Claim 2: a move never loses a task — attack: fail the delete after the add, retry; result: _
- [ ] Claim 3: a list adds nothing when one line is refused — attack: 3 lines, the middle one 300 characters; result: _

## Coverage honesty

- Drag onto the sidebar and the keyboard of the step cannot be driven: the app is never launched on screen. The logic behind both is unit tested; the owner's hands are the proof of the gesture.
