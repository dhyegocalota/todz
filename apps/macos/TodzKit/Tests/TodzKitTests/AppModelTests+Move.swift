import Foundation
import Testing
@testable import TodzKit

private let source = TaskKey(projectIdentifier: "acme-inbox", number: 2)
private let moveKey = "move:acme-inbox:2"

extension AppModelTests {
    @MainActor private func moveHarness(isLockOn: Bool = false, secondTask: TaskRecord? = nil) async throws -> AppModelHarness {
        let harness = try AppModelHarness(isWorkspaceLockOn: isLockOn)
        let acme = harness.seedWorkspace(name: "acme", projectNames: ["launch"])
        let beta = harness.seedWorkspace(name: "beta")
        harness.seedTasks(projectIdentifier: "acme-inbox", count: 2)
        if let secondTask { harness.service.tasksOfProject["acme-inbox"]?[1] = secondTask }
        guard isLockOn else {
            await harness.signedIn()
            await harness.model.selectWorkspaces(.all)
            harness.service.calls = []
            return harness
        }
        harness.store.owner = OwnerCache(
            ownerIdentifier: harness.ownerIdentifier,
            workspaces: [acme, beta],
            activeWorkspaceIdentifier: "acme",
            selection: .chosen(["acme"])
        )
        await harness.signedIn()
        await harness.published()
        return harness
    }

    private func draft(title: String = "Task 2", notes: String? = nil, dueDate: CalendarDate? = nil) -> TaskDraft {
        TaskDraft(title: title, notes: notes, dueDate: dueDate, idempotencyKey: moveKey)
    }

    @Test func theTargetsOfAMoveAreEveryVisibleProjectButTheTasksOwn() async throws {
        let harness = try await moveHarness()
        #expect(harness.model.moveTargets(of: source).map(\.label) == ["acme › launch", "beta › Inbox"])
    }

    @Test func aLockedSessionOffersNoProjectOfAHiddenWorkspace() async throws {
        let harness = try await moveHarness(isLockOn: true)
        #expect(harness.model.moveTargets(of: source).map(\.label) == ["acme › launch"])
    }

    @Test func movingATaskAddsItToTheDestinationUnderTheMoveKeyThenDeletesTheSource() async throws {
        let harness = try await moveHarness()
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.service.calls == [
            .addTasks(session: harness.session, projectIdentifier: "beta-inbox", drafts: [draft()]),
            .deleteTask(session: harness.session, projectIdentifier: "acme-inbox", number: 2, title: "Task 2"),
        ])
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1])
        #expect(harness.model.board.tasks(projectIdentifier: "beta-inbox").map(\.title) == ["Task 2"])
        #expect(harness.model.banner == nil)
    }

    @Test func theNotesAndTheDueDateTravelWithTheTask() async throws {
        var task = MutableTask(number: 2, title: "Task 2", dueDate: CalendarDate(year: 2026, month: 12, day: 24))
        task.notes = "Bring the receipts"
        let harness = try await moveHarness(secondTask: task.record)
        await harness.model.move(task: source, toProject: "acme-launch")
        let carried = draft(notes: "Bring the receipts", dueDate: CalendarDate(year: 2026, month: 12, day: 24))
        #expect(harness.service.calls.first == .addTasks(session: harness.session, projectIdentifier: "acme-launch", drafts: [carried]))
    }

    @Test func aDoneTaskArrivesDone() async throws {
        let done = MutableTask(number: 2, title: "Task 2", state: .done, completedAt: fixedInstant)
        let harness = try await moveHarness(secondTask: done.record)
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.service.calls.map(\.route) == [.addTasks, .completeTasks, .deleteTask])
        #expect(harness.service.calls.dropFirst().first == .completeTasks(session: harness.session, projectIdentifier: "beta-inbox", numbers: [1]))
        #expect(harness.model.board.task(projectIdentifier: "beta-inbox", number: 1)?.state == .done)
    }

    @Test func movingToTheTasksOwnProjectDoesNothing() async throws {
        let harness = try await moveHarness()
        await harness.model.move(task: source, toProject: "acme-inbox")
        #expect(harness.service.calls.isEmpty)
        #expect(harness.model.banner == nil)
    }

    @Test func movingToAWorkspaceTheLockHidesIsRefusedWithoutARequest() async throws {
        let harness = try await moveHarness(isLockOn: true)
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.service.calls.isEmpty)
        #expect(harness.model.banner == .workspaceGone)
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1, 2])
    }

    @Test func anOfflineMoveKeepsTheTaskWhereItWasAndRaisesTheNetworkBanner() async throws {
        let harness = try await moveHarness()
        harness.service.failures[.addTasks] = .unreachable
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.service.calls.map(\.route) == [.addTasks])
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1, 2])
        #expect(harness.model.banner == .network)
    }

    @Test func aFailedDeleteLeavesTheSourceAndARetryAddsUnderTheSameKey() async throws {
        let harness = try await moveHarness()
        harness.service.failures[.deleteTask] = .unreachable
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1, 2])
        harness.service.failures = [:]
        await harness.model.move(task: source, toProject: "beta-inbox")
        let adds = harness.service.calls.filter { $0.route == .addTasks }
        #expect(adds == [.addTasks(session: harness.session, projectIdentifier: "beta-inbox", drafts: [draft()]), .addTasks(session: harness.session, projectIdentifier: "beta-inbox", drafts: [draft()])])
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1])
    }

    @Test func aTaskTheAppNoLongerHoldsIsNotMoved() async throws {
        let harness = try await moveHarness()
        await harness.model.move(task: TaskKey(projectIdentifier: "acme-inbox", number: 9), toProject: "beta-inbox")
        #expect(harness.service.calls.isEmpty)
    }
}
