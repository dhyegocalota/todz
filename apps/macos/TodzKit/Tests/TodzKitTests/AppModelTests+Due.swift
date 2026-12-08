import Foundation
import Testing
@testable import TodzKit

private let inboxIdentifier = "acme-inbox"
private let firstTask = TaskKey(projectIdentifier: inboxIdentifier, number: 1)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let nine = WallTime(hour: 9, minute: 0)

extension AppModelTests {
    @MainActor private func dueHarness(dueTime: WallTime?) async throws -> AppModelHarness {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme")
        var task = MutableTask(number: 1, title: "Call the bank", dueDate: harness.model.today, orderKey: "a0")
        task.dueTime = dueTime
        harness.service.tasksOfProject[inboxIdentifier] = [task.record]
        await harness.signedIn()
        return harness
    }

    @Test func aNewDateAndTimeAreTwoWritesDateFirst() async throws {
        let harness = try await dueHarness(dueTime: nil)
        let tomorrow = harness.model.today.adding(days: 1)
        await harness.model.updateDue(task: firstTask, dueDate: tomorrow, dueTime: nine)
        await harness.flushed()
        #expect(harness.service.calls == [
            .updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueDate(tomorrow)),
            .updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueTime(nine)),
        ])
    }

    @Test func theSameDateWithANewTimeIsOneTimeWrite() async throws {
        let harness = try await dueHarness(dueTime: nine)
        await harness.model.updateDue(task: firstTask, dueDate: harness.model.today, dueTime: halfPastTwo)
        await harness.flushed()
        #expect(harness.service.calls == [.updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueTime(halfPastTwo))])
    }

    @Test func aNewDateKeepingTheTimeIsOneDateWrite() async throws {
        let harness = try await dueHarness(dueTime: nine)
        let tomorrow = harness.model.today.adding(days: 1)
        await harness.model.updateDue(task: firstTask, dueDate: tomorrow, dueTime: nine)
        await harness.flushed()
        #expect(harness.service.calls == [.updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueDate(tomorrow))])
    }

    @Test func theSameDateAndTimeWriteNothing() async throws {
        let harness = try await dueHarness(dueTime: nine)
        await harness.model.updateDue(task: firstTask, dueDate: harness.model.today, dueTime: nine)
        await harness.flushed()
        #expect(harness.service.calls == [])
    }
}
