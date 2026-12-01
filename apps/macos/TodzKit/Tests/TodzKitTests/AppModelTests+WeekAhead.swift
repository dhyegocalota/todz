import Foundation
import Testing
@testable import TodzKit

private let tomorrow = CalendarDate(year: 2026, month: 11, day: 25)

private func due(_ title: String) -> [TaskRecord] {
    [MutableTask(number: 1, title: title, dueDate: tomorrow).record]
}

extension AppModelTests {
    @MainActor private func weekHarness(isLockOn: Bool) async throws -> AppModelHarness {
        let harness = try AppModelHarness(isWorkspaceLockOn: isLockOn)
        harness.seedWorkspace(name: "acme")
        harness.seedWorkspace(name: "side")
        harness.service.tasksOfProject["acme-inbox"] = due("Acme later")
        harness.service.tasksOfProject["side-inbox"] = due("Side later")
        harness.rememberWorkspace(identifier: "acme")
        await harness.signedIn()
        return harness
    }

    @Test func theWeekAheadShowsOnlyTheShownWorkspaces() async throws {
        let harness = try await weekHarness(isLockOn: false)
        let weekAhead = try #require(harness.model.weekAhead)
        #expect(weekAhead.shownDays.flatMap(\.tasks).map(\.task.title) == ["Acme later"])
        #expect(weekAhead.totalCount == 1)
    }

    @Test func selectingAllBringsTheOtherWorkspacesIn() async throws {
        let harness = try await weekHarness(isLockOn: false)
        await harness.model.selectWorkspaces(.all)
        let weekAhead = try #require(harness.model.weekAhead)
        #expect(weekAhead.shownDays.flatMap(\.tasks).map(\.task.title) == ["Acme later", "Side later"])
        #expect(weekAhead.totalCount == 2)
    }

    @Test func aLockedWorkspaceNeverReachesTheWeekAhead() async throws {
        let harness = try await weekHarness(isLockOn: true)
        let weekAhead = try #require(harness.model.weekAhead)
        #expect(weekAhead.shownDays.flatMap(\.tasks).map(\.task.title) == ["Acme later"])
    }

    @Test func signedOutThereIsNoWeekAhead() throws {
        let harness = try AppModelHarness()
        #expect(harness.model.weekAhead == nil)
    }
}
