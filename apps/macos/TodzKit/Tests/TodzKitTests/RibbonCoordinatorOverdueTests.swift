import Foundation
import Testing
@testable import TodzKit

private let fittingWidth = 150.0
private let yieldBudget = 50
private let reviewPullRequest = OverdueMoment.task(RibbonTask(number: 12, title: "Review PR"))
private let reminder = ReminderAnnouncement(
    key: TaskKey(projectIdentifier: "p1", number: 7),
    title: "Call the bank",
    dueDate: CalendarDate(year: 2026, month: 12, day: 3),
    dueTime: WallTime(hour: 14, minute: 30),
    preset: .atTime
)

@MainActor private final class OverdueRibbonWorld {
    var isLocked = false
    var isPopoverVisible = false
}

@MainActor private struct OverdueRibbonBench {
    let gate = ProactiveGate(respectsFocus: true)
    let pause = HeldPause()
    let world = OverdueRibbonWorld()
    let domain: EmptyDomain
    let coordinator: RibbonCoordinator

    init() throws {
        domain = try EmptyDomain()
        RibbonPreference.registerDefaults(in: domain.defaults)
        let timeZone = try ReminderFixtures.zone(harnessTimeZoneIdentifier)
        let pause = pause
        let world = world
        coordinator = RibbonCoordinator(
            gate: gate,
            preference: RibbonPreference(defaults: domain.defaults, domainName: domain.name),
            isDayCloseOn: { false },
            timeZone: timeZone,
            pause: { try await pause.pause($0) },
            content: { nil },
            isScreenLocked: { world.isLocked },
            isPopoverVisible: { world.isPopoverVisible },
            isMotionReduced: { false },
            textWidth: { _ in fittingWidth }
        )
    }

    func shown(count: Int) async {
        for _ in 0 ..< yieldBudget where pause.durations.count < count {
            await Task.yield()
        }
    }
}

@MainActor @Suite struct RibbonCoordinatorOverdueTests {
    @Test func anOverdueLineUnfoldsInThePill() async throws {
        let bench = try OverdueRibbonBench()
        bench.coordinator.announceOverdue(reviewPullRequest)
        await bench.shown(count: 1)
        #expect(bench.coordinator.presentation?.content == .overdue(reviewPullRequest))
    }

    @Test func anOverdueLineReplacesARibbonAlreadyShowing() async throws {
        let bench = try OverdueRibbonBench()
        bench.coordinator.announce(reminder)
        await bench.shown(count: 1)
        #expect(bench.coordinator.presentation?.content == .reminder(RibbonTask(number: 7, title: "Call the bank"), time: WallTime(hour: 14, minute: 30)))
        bench.coordinator.announceOverdue(reviewPullRequest)
        await bench.shown(count: 2)
        #expect(bench.coordinator.presentation?.content == .overdue(reviewPullRequest))
    }

    @Test func aLockedScreenSkipsTheOverdueLine() throws {
        let bench = try OverdueRibbonBench()
        bench.world.isLocked = true
        bench.coordinator.announceOverdue(reviewPullRequest)
        #expect(bench.coordinator.presentation == nil)
        #expect(bench.coordinator.running == nil)
    }

    @Test func aVisiblePopoverSkipsTheOverdueLine() throws {
        let bench = try OverdueRibbonBench()
        bench.world.isPopoverVisible = true
        bench.coordinator.announceOverdue(reviewPullRequest)
        #expect(bench.coordinator.presentation == nil)
        #expect(bench.coordinator.running == nil)
    }
}
