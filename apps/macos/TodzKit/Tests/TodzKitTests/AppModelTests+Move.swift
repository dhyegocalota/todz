import Foundation
import Testing
@testable import TodzKit

private let source = TaskKey(projectIdentifier: "acme-inbox", number: 2)

extension AppModelTests {
    @MainActor private func moveHarness(isLockOn: Bool = false, secondTask: TaskRecord? = nil) async throws -> AppModelHarness {
        let harness = try AppModelHarness(isWorkspaceLockOn: isLockOn)
        let acme = harness.seedWorkspace(name: "acme", projectNames: ["launch"])
        let beta = harness.seedWorkspace(name: "beta")
        harness.seedTasks(projectIdentifier: "acme-inbox", count: 2)
        if let secondTask { harness.service.tasksOfProject["acme-inbox"]?[1] = secondTask }
        harness.store.owner = OwnerCache(
            ownerIdentifier: harness.ownerIdentifier,
            workspaces: [acme, beta],
            activeWorkspaceIdentifier: "acme",
            selection: isLockOn ? .chosen(["acme"]) : .all
        )
        await harness.signedIn()
        await harness.published()
        return harness
    }

    @Test func theTargetsOfAMoveAreEveryVisibleProjectButTheTasksOwn() async throws {
        let harness = try await moveHarness()
        #expect(harness.model.moveTargets(of: source).map(\.label) == ["acme › launch", "beta › Inbox"])
    }

    @Test func aLockedSessionOffersNoProjectOfAHiddenWorkspace() async throws {
        let harness = try await moveHarness(isLockOn: true)
        #expect(harness.model.moveTargets(of: source).map(\.label) == ["acme › launch"])
    }

    @Test func movingATaskSendsOneMoveAndSwapsTheTaskBetweenTheBoards() async throws {
        let harness = try await moveHarness()
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.service.calls == [.moveTask(session: harness.session, projectIdentifier: "acme-inbox", number: 2, destination: "beta-inbox")])
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1])
        #expect(harness.model.board.tasks(projectIdentifier: "beta-inbox").map(\.title) == ["Task 2"])
        #expect(harness.model.banner == nil)
    }

    @Test func theArrivalKeepsTheNotesTheDueDateAndTheDoneState() async throws {
        var task = MutableTask(number: 2, title: "Task 2", dueDate: CalendarDate(year: 2026, month: 12, day: 24), state: .done, completedAt: fixedInstant)
        task.notes = "Bring the receipts"
        let harness = try await moveHarness(secondTask: task.record)
        await harness.model.move(task: source, toProject: "acme-launch")
        let arrived = try #require(harness.model.board.task(projectIdentifier: "acme-launch", number: 1))
        #expect(arrived.notes == "Bring the receipts")
        #expect(arrived.dueDate == CalendarDate(year: 2026, month: 12, day: 24))
        #expect(arrived.state == .done)
    }

    @Test func editsStillWaitingToBeSentFollowTheTaskToItsNewProject() async throws {
        let harness = try await moveHarness()
        harness.service.failures[.updateTask] = .unreachable
        await harness.model.updateDueDate(task: source, dueDate: CalendarDate(year: 2026, month: 12, day: 24))
        await harness.model.move(task: source, toProject: "beta-inbox")
        let arrivalKey = TaskKey(projectIdentifier: "beta-inbox", number: 1)
        let waiting = harness.model.outbox.pendingChanges.compactMap(\.taskKey)
        #expect(waiting == [arrivalKey])
        let shown = harness.model.board.applying(harness.model.outbox)
        #expect(shown.task(projectIdentifier: "beta-inbox", number: 1)?.dueDate == CalendarDate(year: 2026, month: 12, day: 24))
    }

    @Test func theMovedTaskIsNoLongerSelected() async throws {
        let harness = try await moveHarness()
        harness.model.selectedTask = source
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.model.selectedTask == nil)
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
        harness.service.failures[.moveTask] = .unreachable
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1, 2])
        #expect(harness.model.banner == .network)
    }

    @Test func aRetryAfterAnOfflineMoveSucceeds() async throws {
        let harness = try await moveHarness()
        harness.service.failures[.moveTask] = .unreachable
        await harness.model.move(task: source, toProject: "beta-inbox")
        harness.service.failures = [:]
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.number) == [1])
        #expect(harness.model.board.tasks(projectIdentifier: "beta-inbox").map(\.title) == ["Task 2"])
    }

    @Test func aTaskTheAppNoLongerHoldsIsNotMoved() async throws {
        let harness = try await moveHarness()
        await harness.model.move(task: TaskKey(projectIdentifier: "acme-inbox", number: 9), toProject: "beta-inbox")
        #expect(harness.service.calls.isEmpty)
    }

    @Test func aDestinationTheServerDoesNotKnowReloadsAndRaisesTheProjectGoneBanner() async throws {
        let harness = try await moveHarness()
        harness.service.failures[.moveTask] = .notFound
        await harness.model.move(task: source, toProject: "beta-inbox")
        #expect(harness.model.banner == .projectGone)
    }
}
