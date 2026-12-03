import Foundation
import Testing
@testable import TodzKit

private let inboxIdentifier = "acme-inbox"
private let lateTask = TaskKey(projectIdentifier: inboxIdentifier, number: 1)

extension AppModelTests {
    @MainActor private func overdueHarness() async throws -> AppModelHarness {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        harness.service.tasksOfProject[inboxIdentifier] = [
            MutableTask(number: 1, title: "Review PR", dueDate: harness.model.today.adding(days: -1), orderKey: "a0").record,
            MutableTask(number: 2, title: "Write notes", dueDate: harness.model.today, orderKey: "a1").record
        ]
        return harness
    }

    @Test func theOverdueBoardIsNilWhileTodayIsUnknown() async throws {
        let harness = try await overdueHarness()
        #expect(harness.model.overdueBoard == nil)
        await harness.signedIn()
        #expect(harness.model.overdueBoard?.overdueCount == 1)
    }

    @Test func completingTheOverdueTaskClearsTheCount() async throws {
        let harness = try await overdueHarness()
        await harness.signedIn()
        await harness.model.complete(task: lateTask)
        #expect(harness.model.overdueBoard?.overdueCount == 0)
    }
}
