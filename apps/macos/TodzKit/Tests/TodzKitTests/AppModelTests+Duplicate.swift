import Foundation
import Testing
@testable import TodzKit

private let inboxIdentifier = "acme-inbox"
private let firstTask = TaskKey(projectIdentifier: inboxIdentifier, number: 1)
private let missingTask = TaskKey(projectIdentifier: inboxIdentifier, number: 9)
private let dueDate = CalendarDate(year: 2026, month: 12, day: 1)
private let notes = "Ask about the fee"

extension AppModelTests {
    @MainActor private func duplicateHarness() async throws -> AppModelHarness {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        harness.seedTasks(projectIdentifier: inboxIdentifier, count: 2)
        var original = MutableTask(number: 1, title: "Call the bank", dueDate: dueDate)
        original.notes = notes
        harness.service.tasksOfProject[inboxIdentifier]?[0] = original.record
        await harness.signedIn()
        return harness
    }

    @Test func duplicatingATaskAddsACopyWithItsTitleNotesAndDueDateToTheSameProject() async throws {
        let harness = try await duplicateHarness()
        await harness.model.duplicate(task: firstTask)
        await harness.flushed()
        let draft = TaskDraft(title: "Call the bank", notes: notes, dueDate: dueDate, idempotencyKey: "key-1")
        #expect(harness.service.calls == [.addTasks(session: harness.session, projectIdentifier: inboxIdentifier, drafts: [draft])])
        #expect(harness.model.board.task(projectIdentifier: inboxIdentifier, number: 3)?.title == "Call the bank")
    }

    @Test func theCopyIsSelectedOnceSaved() async throws {
        let harness = try await duplicateHarness()
        await harness.model.duplicate(task: firstTask)
        await harness.flushed()
        #expect(harness.model.selectedTask == TaskKey(projectIdentifier: inboxIdentifier, number: 3))
    }

    @Test func duplicatingTheShownTitleCopiesAnEditStillWaitingInTheOutbox() async throws {
        let harness = try await duplicateHarness()
        harness.service.failures[.updateTask] = .unreachable
        await harness.model.updateTitle(task: firstTask, title: "Renamed")
        await harness.pause.started()
        await harness.model.duplicate(task: firstTask)
        harness.service.failures = [:]
        harness.pause.release()
        await harness.flushed()
        let added = harness.service.calls.filter { $0.route == .addTasks }
        #expect(added == [.addTasks(session: harness.session, projectIdentifier: inboxIdentifier, drafts: [TaskDraft(title: "Renamed", notes: notes, dueDate: dueDate, idempotencyKey: "key-1")])])
    }

    @Test func duplicatingAMissingTaskSendsNothing() async throws {
        let harness = try await duplicateHarness()
        await harness.model.duplicate(task: missingTask)
        await harness.flushed()
        #expect(harness.service.calls == [])
        #expect(harness.keys.issued == [])
    }
}
