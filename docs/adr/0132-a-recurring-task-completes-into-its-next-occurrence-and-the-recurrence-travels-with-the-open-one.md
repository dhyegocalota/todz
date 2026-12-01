# 0132. A recurring task completes into its next occurrence, and the recurrence travels with the open one

- Status: Accepted (the loop's call)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the v1.3 list the owner approved on 2026-12-01: "fazê-la ser recorrente")
- Inspired by: [0018](0018-the-mcp-server-reads-today-in-the-owner-s-time-zone.md), [0102](0102-deleting-a-task-leaves-a-scrubbed-tombstone-for-sync-and-a-move-adds-to-the-destination-before-it-deletes-the-source.md)

The loop's call: recurrence is a field of the task, `recurrence`, never a separate rule object or tool, so the owner API, the app and every MCP client set it the way they set `due_date`: on each draft of an add, on an update (an object sets it, `null` clears it, absence leaves it), and it comes back on every task the owner API returns and in the MCP `show` and `list` text. It has five kinds: `daily`, `weekdays` (Monday to Friday), `weekly` on one to seven `days`, `monthly` on a `day` from 1 to 31, and `every_n_days` with an `interval` from 1 to 365. The shape is checked by the schema (an unknown kind or weekday is a bad request) and the ranges by the task rules (`recurrence_invalid`), like a due date. Completing an open task that has one marks it done, moves the recurrence off it and creates the next occurrence in the same project in the same transaction: same title, notes and recurrence, created by whoever completed it, placed right after the completed task's order key (last when that key would pass the order key limit), due on the first date the rule matches strictly after the later of the task's due date and today, today being the calendar date in the owner's time zone as for every other date rule (ADR 0018). So an undated task gets its first due date from the completion day, a late completion never creates an occurrence that is already overdue, an early one never repeats the date it was due on, and `monthly` on day 31 lands on the last day of a shorter month and returns to 31 in the next long one, because the day is stored, never derived from the last date. The completed task remembers the number of the occurrence it created. Reopening it deletes that occurrence (an ADR 0102 tombstone) and gives the recurrence back when the occurrence is still open and untouched since it was created; otherwise the task reopens without a recurrence and the occurrence keeps it. An undo therefore never leaves two repeating tasks, a completion replayed on a done task creates nothing, a recurrence set by hand on a done task drops the link to its old occurrence, and a reopen meets the open-task cap after it runs, so an undo that takes its occurrence back never trips it. A deleted task's tombstone loses its recurrence and link with its text. A completion charges the fair-use stored bytes of the title and notes each occurrence copies, as a move does, so a recurring task completed in a loop cannot grow storage past the limit unseen; a rule with no date left before 9999-12-31 completes the task without an occurrence. A move carries the recurrence of an open task; a done task has none left to carry. Project store schema version 6 adds `tasks.recurrence` (the JSON below) and `tasks.next_occurrence_number`; nothing changes in D1. A change of recurrence is a history `updated` line with the new field `recurrence`, which the app's history decoder must learn: until it does, an older app fails to decode the history of a task whose recurrence changed, and only that panel.

## Wire contract

```jsonc
// on every task the owner API returns (add, update, complete, reopen, move, the change feed)
"recurrence": null
"recurrence": { "kind": "daily" }
"recurrence": { "kind": "weekdays" }
"recurrence": { "kind": "weekly", "days": ["monday", "thursday"] } // 1–7 of monday…sunday, answered distinct and Monday-first
"recurrence": { "kind": "monthly", "day": 31 }                    // 1–31; a shorter month uses its last day
"recurrence": { "kind": "every_n_days", "interval": 3 }           // 1–365

// POST /owner/projects/{project}/tasks        each draft may carry "recurrence" (absent means null)
// PATCH /owner/projects/{project}/tasks/{n}   "recurrence": object sets, null clears, absent leaves
// POST /owner/projects/{project}/tasks/complete answers, per task:
{ "task": { … }, "already_done": false, "next_occurrence": { …the created task… } | null }
// MCP add (each task), update: the same "recurrence" field and shape
// 422 { "error": "rule_violated", "issue": "recurrence_invalid", "index": null | <draft index> } when a range is broken
// history fields gain "recurrence"
```
