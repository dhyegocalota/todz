import Foundation
import Testing
@testable import TodzKit

private let acmeInbox = "acme-inbox"
private let secretInbox = "secret-inbox"
private let halfPastTwo = WallTime(hour: 14, minute: 30)

extension AppModelTests {
    @MainActor private func timedTask(number: Int, title: String, harness: AppModelHarness, state: TaskState = .open) -> TaskRecord {
        var task = MutableTask(number: number, title: title, dueDate: harness.model.today, state: state, orderKey: "a\(number)")
        task.dueTime = halfPastTwo
        task.reminders = [.atTime]
        return task.record
    }

    @Test func theReminderTasksAreTheOpenTasksOfTheShownWorkspaces() async throws {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        harness.service.tasksOfProject[acmeInbox] = [
            timedTask(number: 1, title: "Call the bank", harness: harness),
            timedTask(number: 2, title: "Pay the rent", harness: harness, state: .done),
        ]
        await harness.signedIn()
        #expect(harness.model.reminderTasks.map(\.key) == [TaskKey(projectIdentifier: acmeInbox, number: 1)])
        #expect(harness.model.reminderPlan.reminders.map(\.identifier) == ["reminder.acme-inbox.1.at_time"])
    }

    @Test func aReminderSetInTheAppIsPlannedBeforeTheServerAnswers() async throws {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        var task = MutableTask(number: 1, title: "Call the bank", dueDate: harness.model.today)
        task.dueTime = halfPastTwo
        harness.service.tasksOfProject[acmeInbox] = [task.record]
        await harness.signedIn()
        await harness.model.updateReminders(task: TaskKey(projectIdentifier: acmeInbox, number: 1), reminders: [.tenMinutesBefore])
        #expect(harness.model.reminderPlan.reminders.map(\.preset) == [.tenMinutesBefore])
    }

    @Test func aLockedAwayWorkspaceHasNoReminderTasks() async throws {
        let harness = try await singleWorkspaceHarness()
        harness.model.board.merge(projectIdentifier: secretInbox, tasks: [timedTask(number: 1, title: "Secret call", harness: harness)])
        harness.model.board.merge(projectIdentifier: acmeInbox, tasks: [timedTask(number: 1, title: "Call the bank", harness: harness)])
        #expect(harness.model.reminderTasks.map(\.task.title) == ["Call the bank"])
    }
}
