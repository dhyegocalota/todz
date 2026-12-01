import Foundation
import Testing
@testable import TodzKit

private let inboxIdentifier = "acme-inbox"
private let firstTask = TaskKey(projectIdentifier: inboxIdentifier, number: 1)
private let halfPastTwo = WallTime(hour: 14, minute: 30)

extension AppModelTests {
    @MainActor private func remindersHarness() async throws -> AppModelHarness {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        harness.service.tasksOfProject[inboxIdentifier] = [
            MutableTask(number: 1, title: "Call the bank", dueDate: harness.model.today, orderKey: "a0").record
        ]
        await harness.signedIn()
        return harness
    }

    @Test func aDueTimeIsOneWriteAndShowsAtOnce() async throws {
        let harness = try await remindersHarness()
        await harness.model.updateDueTime(task: firstTask, dueTime: halfPastTwo)
        await harness.flushed()
        #expect(harness.service.calls == [.updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueTime(halfPastTwo))])
        #expect(harness.model.taskViews?.today.open.first?.task.dueTime == halfPastTwo)
    }

    @Test func remindersAreOneWriteAndCountAsSetInTheApp() async throws {
        let harness = try await remindersHarness()
        await harness.model.updateDueTime(task: firstTask, dueTime: halfPastTwo)
        await harness.model.updateReminders(task: firstTask, reminders: [.fifteenMinutesBefore])
        await harness.flushed()
        #expect(harness.service.calls.last == .updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .reminders([.fifteenMinutesBefore])))
        #expect(harness.model.taskViews?.today.open.first?.task.reminders == [.fifteenMinutesBefore])
        #expect(harness.model.remindersSetCount == 1)
    }

    @Test func clearingRemindersDoesNotCountAsSetting() async throws {
        let harness = try await remindersHarness()
        await harness.model.updateReminders(task: firstTask, reminders: [])
        #expect(harness.model.remindersSetCount == 0)
    }
}
