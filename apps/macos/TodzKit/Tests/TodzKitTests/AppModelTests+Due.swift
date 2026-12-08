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

    @Test func noDateAfterAWaitingTimeClearsTheTimeAndTheReminders() async throws {
        let harness = try await dueHarness(dueTime: nil)
        harness.service.failures[.updateTask] = .unreachable
        await harness.model.updateDue(task: firstTask, dueDate: harness.model.today.adding(days: 1), dueTime: nine)
        await harness.model.updateReminders(task: firstTask, reminders: [.atTime])
        await harness.model.updateDueDate(task: firstTask, dueDate: nil)
        await harness.pause.started()
        let shown = harness.model.board.applying(harness.model.outbox).task(projectIdentifier: inboxIdentifier, number: 1)
        #expect(shown?.dueDate == nil)
        #expect(shown?.dueTime == nil)
        #expect(shown?.reminders == [])
        harness.service.failures = [:]
        harness.pause.release()
        await harness.flushed()
        #expect(Array(harness.service.calls.suffix(3)) == [
            .updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueDate(nil)),
            .updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueTime(nil)),
            .updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .reminders([])),
        ])
    }

    @Test func noDateOnAnUntimedTaskIsOneWrite() async throws {
        let harness = try await dueHarness(dueTime: nil)
        await harness.model.updateDueDate(task: firstTask, dueDate: nil)
        await harness.flushed()
        #expect(harness.service.calls == [.updateTask(session: harness.session, projectIdentifier: inboxIdentifier, number: 1, patch: .dueDate(nil))])
    }

    @Test func theSameDateAndTimeWriteNothing() async throws {
        let harness = try await dueHarness(dueTime: nine)
        await harness.model.updateDue(task: firstTask, dueDate: harness.model.today, dueTime: nine)
        await harness.flushed()
        #expect(harness.service.calls == [])
    }
}
