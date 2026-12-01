import Testing
@testable import TodzKit

private let inbox = Project(identifier: "acme-inbox", name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let dueDate = CalendarDate(year: 2026, month: 12, day: 1)

private func boardTask(
    title: String = "Call the bank",
    notes: String? = nil,
    dueDate: CalendarDate? = nil,
    state: TaskState = .open,
    workspaceName: String? = "Acme"
) -> BoardTask {
    var task = MutableTask(number: 7, title: title, dueDate: dueDate, state: state, completedAt: state == .done ? fixedInstant : nil)
    task.notes = notes
    return BoardTask(project: inbox, task: task.record, workspaceName: workspaceName)
}

@Suite struct TaskMarkdownTests {
    @Test func aTaskWithEverythingListsItsFactsThenItsNotes() {
        let markdown = TaskMarkdown.of(boardTask(notes: "Ask about the fee", dueDate: dueDate))
        #expect(markdown == "# Call the bank\n\n- Task: T-7\n- Project: Acme › Inbox\n- Due: 2026-12-01\n\nAsk about the fee")
    }

    @Test func aTaskWithoutADueDateHasNoDueLine() {
        let markdown = TaskMarkdown.of(boardTask(notes: "Ask about the fee"))
        #expect(markdown == "# Call the bank\n\n- Task: T-7\n- Project: Acme › Inbox\n\nAsk about the fee")
    }

    @Test func aTaskWithoutNotesEndsAfterTheList() {
        let markdown = TaskMarkdown.of(boardTask(dueDate: dueDate))
        #expect(markdown == "# Call the bank\n\n- Task: T-7\n- Project: Acme › Inbox\n- Due: 2026-12-01")
    }

    @Test func aTaskWithoutNotesOrADueDateIsTheTitleAndTwoFacts() {
        let markdown = TaskMarkdown.of(boardTask())
        #expect(markdown == "# Call the bank\n\n- Task: T-7\n- Project: Acme › Inbox")
    }

    @Test func aTaskWithoutAWorkspaceNameNamesOnlyItsProject() {
        let markdown = TaskMarkdown.of(boardTask(workspaceName: nil))
        #expect(markdown == "# Call the bank\n\n- Task: T-7\n- Project: Inbox")
    }

    @Test func markdownInTheTitleAndNotesIsKeptVerbatim() {
        let notes = "## Plan\n\n- [ ] **one**\n- `two`\n\n```swift\nlet x = 1\n```"
        let markdown = TaskMarkdown.of(boardTask(title: "Fix `parse` in *draft*", notes: notes))
        #expect(markdown == "# Fix `parse` in *draft*\n\n- Task: T-7\n- Project: Acme › Inbox\n\n" + notes)
    }

    @Test func aDoneTaskIsFormattedLikeAnOpenOne() {
        let open = TaskMarkdown.of(boardTask(notes: "Ask", dueDate: dueDate))
        let done = TaskMarkdown.of(boardTask(notes: "Ask", dueDate: dueDate, state: .done))
        #expect(done == open)
    }
}
