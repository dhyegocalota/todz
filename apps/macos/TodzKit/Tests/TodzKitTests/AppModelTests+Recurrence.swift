import Foundation
import Testing
@testable import TodzKit

private let inboxIdentifier = "acme-inbox"
private let firstTask = TaskKey(projectIdentifier: inboxIdentifier, number: 1)

extension AppModelTests {
    @MainActor private func recurrenceHarness(firstRecurrence: TaskRecurrence? = nil) async throws -> AppModelHarness {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        harness.seedTasks(projectIdentifier: inboxIdentifier, count: 2)
        harness.rememberWorkspace(identifier: "acme")
        if let firstRecurrence {
            var task = MutableTask(harness.service.tasksOfProject[inboxIdentifier]![0])
            task.recurrence = firstRecurrence
            harness.service.tasksOfProject[inboxIdentifier]?[0] = task.record
        }
        await harness.signedIn()
        return harness
    }

    @Test func settingARecurrenceSendsOnePatchAndTheBoardShowsIt() async throws {
        let harness = try await recurrenceHarness()
        await harness.model.updateRecurrence(task: firstTask, recurrence: .weekly(days: [.monday, .thursday]))
        await harness.flushed()
        let patch = TaskPatch.recurrence(.weekly(days: [.monday, .thursday]))
        #expect(harness.service.calls == [.updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: patch)])
        #expect(harness.model.board.task(projectIdentifier: inboxIdentifier, number: 1)?.recurrence == .weekly(days: [.monday, .thursday]))
    }

    @Test func aRecurrenceShowsAtOnceWhileItWaitsToBeSent() async throws {
        let harness = try await recurrenceHarness()
        harness.service.failures[.updateTask] = .unreachable
        await harness.model.updateRecurrence(task: firstTask, recurrence: .daily)
        let shown = harness.model.board.applying(harness.model.outbox)
        #expect(shown.task(projectIdentifier: inboxIdentifier, number: 1)?.recurrence == .daily)
        #expect(harness.model.board.task(projectIdentifier: inboxIdentifier, number: 1)?.recurrence == nil)
    }

    @Test func clearingTheRecurrenceSendsANull() async throws {
        let harness = try await recurrenceHarness(firstRecurrence: .daily)
        await harness.model.updateRecurrence(task: firstTask, recurrence: nil)
        await harness.flushed()
        #expect(harness.service.calls == [.updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .recurrence(nil))])
        #expect(harness.model.board.task(projectIdentifier: inboxIdentifier, number: 1)?.recurrence == nil)
    }

    @Test(arguments: [TaskRecurrence.weekly(days: []), .monthly(day: 0), .monthly(day: 32), .everyNDays(interval: 0), .everyNDays(interval: 366)])
    func aRecurrenceOutOfRangeIsRefusedBeforeItIsQueued(recurrence: TaskRecurrence) async throws {
        let harness = try await recurrenceHarness()
        await harness.model.updateRecurrence(task: firstTask, recurrence: recurrence)
        #expect(harness.model.waitingChangeCount == 0)
        #expect(harness.model.ruleIssues[.taskField(firstTask, .recurrence)] == .recurrenceInvalid)
    }

    @Test func completingARecurringTaskShowsTheNextOccurrenceAtOnce() async throws {
        let harness = try await recurrenceHarness(firstRecurrence: .weekdays)
        await harness.model.complete(task: firstTask)
        await harness.flushed()
        let tasks = harness.model.board.tasks(projectIdentifier: inboxIdentifier)
        #expect(tasks.map(\.number) == [1, 2, 3])
        #expect(tasks.map(\.state) == [.done, .open, .open])
        #expect(tasks.last?.recurrence == .weekdays)
    }

    @Test func completingAPlainTaskAddsNothing() async throws {
        let harness = try await recurrenceHarness()
        await harness.model.complete(task: firstTask)
        await harness.flushed()
        #expect(harness.model.board.tasks(projectIdentifier: inboxIdentifier).map(\.number) == [1, 2])
    }
}
