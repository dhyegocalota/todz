import Foundation
import Testing
@testable import TodzKit

private let acmeInbox = AddTaskDestination(projectIdentifier: "acme-inbox", dueDate: nil)

extension AppModelTests {
    @MainActor private func addFlowHarness(isLockOn: Bool = false, keptWorkspaces: [String]? = nil) async throws -> AppModelHarness {
        let harness = try AppModelHarness(isWorkspaceLockOn: isLockOn)
        let acme = harness.seedWorkspace(name: "acme", projectNames: ["launch"])
        let beta = harness.seedWorkspace(name: "beta")
        let gamma = harness.seedWorkspace(name: "gamma", projectNames: ["garden"])
        harness.store.owner = OwnerCache(
            ownerIdentifier: harness.ownerIdentifier,
            workspaces: [acme, beta, gamma],
            activeWorkspaceIdentifier: keptWorkspaces?.first ?? acme.identifier,
            selection: keptWorkspaces.map { .chosen(Set($0)) } ?? .all
        )
        await harness.signedIn()
        await harness.published()
        return harness
    }

    @Test func severalVisibleWorkspacesOfferEveryProjectAndAskForTheDestination() async throws {
        let harness = try await addFlowHarness()
        #expect(harness.model.choosesAddDestination)
        #expect(harness.model.destinationOptions.map(\.label) == ["acme › Inbox", "acme › launch", "beta › Inbox", "gamma › Inbox", "gamma › garden"])
        #expect(harness.model.destinationOptions.map(\.projectIdentifier) == ["acme-inbox", "acme-launch", "beta-inbox", "gamma-inbox", "gamma-garden"])
    }

    @Test func oneVisibleWorkspaceSkipsTheDestinationStep() async throws {
        let harness = try AppModelHarness()
        harness.seedWorkspace(name: "acme", projectNames: ["launch"])
        await harness.signedIn()
        #expect(!harness.model.choosesAddDestination)
        #expect(harness.model.destinationOptions.map(\.label) == ["acme › Inbox", "acme › launch"])
    }

    @Test func theLastDestinationOfASurfaceIsPreselectedAndTheOtherSurfaceKeepsItsOwn() async throws {
        let harness = try await addFlowHarness()
        let today = AddTaskDestination(projectIdentifier: "acme-inbox", dueDate: harness.model.today)
        let beta = AddTaskDestination(projectIdentifier: "beta-inbox", dueDate: harness.model.today)
        #expect(harness.model.addDestination(for: .menuBar, fallback: today) == today)
        harness.model.rememberAddDestination(beta, for: .menuBar)
        #expect(harness.model.addDestination(for: .menuBar, fallback: today) == beta)
        #expect(harness.model.addDestination(for: .mainWindow, fallback: today) == today)
    }

    @Test func aRememberedDestinationKeepsTheDueDateOfTheSurface() async throws {
        let harness = try await addFlowHarness()
        harness.destinationMemory.remember(projectIdentifier: "beta-inbox", for: .menuBar)
        let today = AddTaskDestination(projectIdentifier: "acme-inbox", dueDate: harness.model.today)
        let preselected = harness.model.addDestination(for: .menuBar, fallback: today)
        #expect(preselected == AddTaskDestination(projectIdentifier: "beta-inbox", dueDate: harness.model.today))
    }

    @Test func aRememberedProjectThatNoLongerExistsFallsBack() async throws {
        let harness = try await addFlowHarness()
        harness.destinationMemory.remember(projectIdentifier: "acme-gone", for: .mainWindow)
        #expect(harness.model.addDestination(for: .mainWindow, fallback: acmeInbox) == acmeInbox)
    }

    @Test func aLockedSessionOffersOnlyTheKeptWorkspacesAndNeverUsesAHiddenOne() async throws {
        let harness = try await addFlowHarness(isLockOn: true, keptWorkspaces: ["acme", "beta"])
        harness.destinationMemory.remember(projectIdentifier: "gamma-garden", for: .menuBar)
        #expect(harness.model.choosesAddDestination)
        #expect(harness.model.destinationOptions.map(\.label) == ["acme › Inbox", "acme › launch", "beta › Inbox"])
        #expect(harness.model.addDestination(for: .menuBar, fallback: acmeInbox) == acmeInbox)
    }

    @Test func aLockedSessionWithOneKeptWorkspaceSkipsTheStep() async throws {
        let harness = try await addFlowHarness(isLockOn: true, keptWorkspaces: ["acme"])
        #expect(!harness.model.choosesAddDestination)
        #expect(harness.model.destinationOptions.map(\.label) == ["acme › Inbox", "acme › launch"])
    }

    @Test func severalTitlesAreSentOneRequestEachInOrderWithTheirOwnKeys() async throws {
        let harness = try await addFlowHarness()
        await harness.model.addTasks(titles: ["One", "Two", "Three"], projectIdentifier: "acme-inbox", dueDate: nil)
        await harness.flushed()
        let drafts = ["One", "Two", "Three"].enumerated().map { TaskDraft(title: $1, notes: nil, dueDate: nil, idempotencyKey: "key-\($0 + 1)") }
        let expected = drafts.map { FakeCall.addTasks(session: harness.session, projectIdentifier: "acme-inbox", drafts: [$0]) }
        #expect(harness.service.calls.filter { $0.route == .addTasks } == expected)
        #expect(harness.model.board.tasks(projectIdentifier: "acme-inbox").map(\.title) == ["One", "Two", "Three"])
    }

    @Test func theTitlesOfAListCarryTheDueDateOfTheSurface() async throws {
        let harness = try await addFlowHarness()
        let today = harness.model.today
        await harness.model.addTasks(titles: ["One", "Two"], projectIdentifier: "beta-inbox", dueDate: today)
        await harness.flushed()
        let sent = harness.service.calls.compactMap { call -> [TaskDraft]? in
            guard case let .addTasks(_, projectIdentifier, drafts) = call, projectIdentifier == "beta-inbox" else { return nil }
            return drafts
        }
        #expect(sent.flatMap { $0 }.map(\.dueDate) == [today, today])
    }

    @Test func aListWithARefusedTitleAddsNothingAndRaisesTheIssue() async throws {
        let harness = try await addFlowHarness()
        let tooLong = String(repeating: "a", count: TaskLimits.titleMaxLength + 1)
        await harness.model.addTasks(titles: ["One", tooLong, "Three"], projectIdentifier: "acme-inbox", dueDate: nil)
        #expect(harness.model.waitingChangeCount == 0)
        #expect(harness.keys.issued.isEmpty)
        #expect(harness.model.ruleIssues[.newTask(projectIdentifier: "acme-inbox")] == .titleTooLong)
        #expect(harness.service.calls.filter { $0.route == .addTasks }.isEmpty)
    }

    @Test func aListIntoAWorkspaceTheLockHidesIsRefused() async throws {
        let harness = try await addFlowHarness(isLockOn: true, keptWorkspaces: ["acme", "beta"])
        await harness.model.addTasks(titles: ["One", "Two"], projectIdentifier: "gamma-garden", dueDate: nil)
        await harness.flushed()
        #expect(harness.model.waitingChangeCount == 0)
        #expect(harness.model.banner == .workspaceGone)
        #expect(harness.service.calls.filter { $0.route == .addTasks }.isEmpty)
    }

    @Test func aDestinationTheLockHidesIsNeverRemembered() async throws {
        let harness = try await addFlowHarness(isLockOn: true, keptWorkspaces: ["acme", "beta"])
        harness.model.rememberAddDestination(AddTaskDestination(projectIdentifier: "gamma-garden", dueDate: nil), for: .menuBar)
        #expect(harness.destinationMemory.remembered(for: .menuBar) == nil)
        harness.model.rememberAddDestination(AddTaskDestination(projectIdentifier: "beta-inbox", dueDate: nil), for: .menuBar)
        #expect(harness.destinationMemory.remembered(for: .menuBar) == "beta-inbox")
    }

    @Test func signingOutForgetsEverySurfacesDestination() async throws {
        let harness = try await addFlowHarness()
        AddSurface.allCases.forEach { harness.destinationMemory.remember(projectIdentifier: "acme-inbox", for: $0) }
        await harness.model.signOut()
        #expect(AddSurface.allCases.allSatisfy { harness.destinationMemory.remembered(for: $0) == nil })
    }

    @Test func aListLongerThanTheServerBatchIsRefusedWhole() async throws {
        let harness = try await addFlowHarness()
        let titles = (1...(TaskLimits.batchMaxSize + 1)).map { "Task \($0)" }
        await harness.model.addTasks(titles: titles, projectIdentifier: "acme-inbox", dueDate: nil)
        #expect(harness.model.waitingChangeCount == 0)
        #expect(harness.model.ruleIssues[.newTask(projectIdentifier: "acme-inbox")] == .batchTooLarge)
    }

    @Test func aListOfExactlyTheServerBatchIsQueued() async throws {
        let harness = try await addFlowHarness()
        let titles = (1...TaskLimits.batchMaxSize).map { "Task \($0)" }
        harness.service.failures[.addTasks] = .unreachable
        await harness.model.addTasks(titles: titles, projectIdentifier: "acme-inbox", dueDate: nil)
        #expect(harness.model.waitingChangeCount == TaskLimits.batchMaxSize)
    }

    @Test func aSingleTitleStillSelectsTheTaskWhenSaved() async throws {
        let harness = try await addFlowHarness()
        harness.model.selectedTask = nil
        await harness.model.addTasks(titles: ["One"], projectIdentifier: "acme-inbox", dueDate: nil, selection: .selectWhenSaved)
        await harness.flushed()
        #expect(harness.model.selectedTask == TaskKey(projectIdentifier: "acme-inbox", number: 1))
    }
}
