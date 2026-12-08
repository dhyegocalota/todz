# A waiting change replaced in place can jump ahead of a change that depends on it
- Date: 2026-12-08
- Inspired by: the popover quick due review, where the reviewer's outbox probe queued Tomorrow at 09:00 (a date, then a time) and then No date, and the time was sent after the cleared date
- Revisited: 2026-12-08 — still true

## Signal
After a few ordinary clicks while the app is offline or a write is in flight, a task shows a field that its other fields no longer allow, here a due time with no due date. On reconnect the server refuses the later write (`DueTimeInvalid`) and the owner sees a refused change.

## Cause
The outbox keeps one waiting change per task and field: a new change of the same field replaces the waiting one in its old position (`Outbox.appending`, ADR 0028). `[dueDate(tomorrow), dueTime(09:00)]` followed by `dueDate(nil)` becomes `[dueDate(nil), dueTime(09:00)]`. The cleared date now goes out ahead of a time that needs a date. The server clears the time and the reminders together with the date, but only for the write that clears the date, not for the writes queued after it.

## Do
- When a write makes other fields invalid on the server, queue the clears of those fields with it, as `updateDueDate(nil)` queues `dueTime(nil)` and `reminders([])`. The replace-in-place then overwrites any waiting value of those fields too.
- A test for a multi-field write holds the first write (an unreachable server and `harness.pause`) and asserts both the shown task and the order of the calls once sending resumes.

## Anchor
- `apps/macos/TodzKit/Sources/TodzKit/Outbox.swift` (`appending`, `isReplaceable`)
- `apps/macos/TodzKit/Sources/TodzKit/AppModel+Tasks.swift` (`updateDueDate`, `updateDue`)
- `apps/macos/TodzKit/Tests/TodzKitTests/AppModelTests+Due.swift` (`noDateAfterAWaitingTimeClearsTheTimeAndTheReminders`)
