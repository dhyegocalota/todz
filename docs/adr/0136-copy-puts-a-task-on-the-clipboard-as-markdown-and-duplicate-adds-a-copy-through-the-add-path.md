# 0136. Copy puts a task on the clipboard as Markdown, and Duplicate adds a copy through the add path

- Status: Accepted (the loop's call)
- Date: 2026-12-01
- Deciders: Claude (the build loop's call, under the owner's v1.3 list of 2026-12-01: "também quero poder ter botão de copiar uma task"; Duplicate is the loop's addition)
- Inspired by: [task-notes spec](../features/task-notes/spec.md), the MCP tools that take a task id such as `T-12`

The loop's call: Copy as Markdown writes the task as `# <title>`, a blank line, a list of `- Task: T-<number>`, `- Project: <workspace> › <project>` and, when it has one, `- Due: <YYYY-MM-DD>`, then a blank line and the notes as written, so an agent reads it as the owner sees it and can act on it through MCP by its id. The labels are English and the date is ISO 8601 whatever the app's language, because the reader is an agent, as for `llms.txt` and the MCP tool descriptions. ⌘C copies the selected task only while the list (or a popover row) has focus, through `onCopyCommand`, so ⌘C in any text field still copies its text; the Task menu item carries no key equivalent for the same reason. Duplicate adds a new open task with the same title, notes and due date to the same project through the outbox's `.add`, the path the add field uses, and selects it once saved; ⌘D runs it while the list or a popover row has focus. `TaskMarkdown` and `AppModel.duplicate(task:)` live in TodzKit and are tested there.
