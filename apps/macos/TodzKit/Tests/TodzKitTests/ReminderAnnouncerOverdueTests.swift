import Foundation
import Testing
@testable import TodzKit

private let secondsPerMinute: TimeInterval = 60
private let yieldBudget = 50
private let projectIdentifier = "p1"
private let project = Project(identifier: projectIdentifier, name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let today = CalendarDate(year: 2026, month: 12, day: 3)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let reviewPullRequest = OverdueMoment.task(RibbonTask(number: 12, title: "Review PR"))

private func boardTask(_ number: Int, title: String = "Review PR", dueTime: WallTime) -> BoardTask {
    var task = MutableTask(number: number, title: title, dueDate: today)
    task.dueTime = dueTime
    return BoardTask(project: project, task: task.record)
}

@MainActor private final class OverdueWorld {
    var open: [BoardTask] = [boardTask(12, dueTime: halfPastTwo)]
    var reminders: [ReminderTask] = []
    var isFlagOn = true
    private(set) var moments: [OverdueMoment] = []
    private(set) var reminded: [ReminderAnnouncement] = []

    var onMoment: () -> Void = {}

    func record(_ moment: OverdueMoment) {
        moments.append(moment)
        onMoment()
    }

    func record(_ announcement: ReminderAnnouncement) {
        reminded.append(announcement)
    }
}

@MainActor private struct OverdueBench {
    let gate = ProactiveGate(respectsFocus: true)
    let clock = HarnessClock()
    let pause = HeldPause()
    let world = OverdueWorld()
    let domain: EmptyDomain
    let timeZone: TimeZone
    let announcer: ReminderAnnouncer

    init(hour: Int, minute: Int, domain: EmptyDomain? = nil) throws {
        let timeZone = try ReminderFixtures.zone(harnessTimeZoneIdentifier)
        let domain = try domain ?? EmptyDomain()
        self.timeZone = timeZone
        self.domain = domain
        let clock = clock
        let pause = pause
        let world = world
        announcer = ReminderAnnouncer(
            gate: gate,
            now: { clock.now },
            pause: { try await pause.pause($0) },
            plan: { ReminderPlan(tasks: world.reminders, timeZone: timeZone) },
            overdue: {
                guard world.isFlagOn else { return nil }
                let wallTime = WallTime.now(in: timeZone, at: clock.now)
                return OverdueBoard(open: world.open, today: today, wallTime: wallTime, timeZone: timeZone)
            },
            ledger: OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name),
            announce: { world.record($0) },
            announceOverdue: { world.record($0) }
        )
        try at(hour: hour, minute: minute)
    }

    func at(hour: Int, minute: Int) throws {
        clock.now = try ReminderFixtures.instant(2026, 12, 3, hour, minute, in: timeZone)
    }

    func armed(count: Int = 1) async {
        announcer.refresh()
        for _ in 0 ..< yieldBudget where pause.durations.count < count {
            await Task.yield()
        }
    }

    func wake(hour: Int, minute: Int) async throws {
        try at(hour: hour, minute: minute)
        let waiting = announcer.waiting
        pause.release()
        await waiting?.value
    }

    func released(hour: Int, minute: Int) async throws {
        try at(hour: hour, minute: minute)
        gate.setQuiet(false)
        await announcer.releaseTaking?.value
    }
}

@MainActor @Suite struct ReminderAnnouncerOverdueTests {
    @Test func aCrossingIsAnnouncedOnceAtItsMinute() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        await bench.armed()
        try await bench.wake(hour: 14, minute: 31)
        #expect(bench.world.moments == [reviewPullRequest])
        bench.announcer.refresh()
        #expect(bench.world.moments == [reviewPullRequest])
    }

    @Test func aNestedRefreshLeavesExactlyOnePendingWait() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        bench.world.open = [boardTask(12, dueTime: halfPastTwo), boardTask(13, dueTime: WallTime(hour: 16, minute: 0))]
        bench.world.onMoment = { [announcer = bench.announcer] in announcer.refresh() }
        await bench.armed()
        try await bench.wake(hour: 14, minute: 31)
        for _ in 0 ..< yieldBudget {
            await Task.yield()
        }
        #expect(bench.world.moments == [reviewPullRequest])
        #expect(bench.pause.heldCount == 1)
    }

    @Test func theOneWaitArmsTheSoonerOfReminderAndCrossing() async throws {
        let bench = try OverdueBench(hour: 14, minute: 0)
        bench.world.reminders = [ReminderFixtures.task(number: 13, dueDate: today, dueTime: WallTime(hour: 14, minute: 45), reminders: [.atTime])]
        await bench.armed()
        #expect(bench.pause.durations == [.seconds(31 * secondsPerMinute)])
    }

    @Test func aReminderSoonerThanTheCrossingKeepsTheWait() async throws {
        let bench = try OverdueBench(hour: 14, minute: 0)
        bench.world.reminders = [ReminderFixtures.task(number: 13, dueDate: today, dueTime: WallTime(hour: 14, minute: 15), reminders: [.atTime])]
        await bench.armed()
        #expect(bench.pause.durations == [.seconds(15 * secondsPerMinute)])
    }

    @Test func crossingsInTheSameMinuteAreOneBatch() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        bench.world.open = [boardTask(12, dueTime: halfPastTwo), boardTask(13, dueTime: halfPastTwo), boardTask(14, dueTime: halfPastTwo)]
        await bench.armed()
        try await bench.wake(hour: 14, minute: 31)
        #expect(bench.world.moments == [.batch(count: 3)])
    }

    @Test func theCountIsPublishedOnEveryRefresh() throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        bench.announcer.refresh()
        #expect(bench.announcer.overdueCount == 0)
        try bench.at(hour: 14, minute: 31)
        bench.announcer.refresh()
        #expect(bench.announcer.overdueCount == 1)
    }

    @Test func aRelaunchDoesNotRepeatTheMoment() async throws {
        let first = try OverdueBench(hour: 14, minute: 29)
        await first.armed()
        try await first.wake(hour: 14, minute: 31)
        #expect(first.world.moments == [reviewPullRequest])
        let relaunched = try OverdueBench(hour: 14, minute: 33, domain: first.domain)
        relaunched.announcer.refresh()
        #expect(relaunched.world.moments == [])
    }

    @Test func aMomentMissedByMoreThanFiveMinutesIsNotAnnounced() throws {
        let bench = try OverdueBench(hour: 14, minute: 37)
        bench.announcer.refresh()
        #expect(bench.world.moments == [])
        #expect(bench.announcer.overdueCount == 1)
    }

    @Test func aQuietGateHoldsAndReleasesOnce() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        await bench.armed()
        bench.gate.setQuiet(true)
        try await bench.wake(hour: 14, minute: 31)
        #expect(bench.world.moments == [])
        try bench.at(hour: 15, minute: 10)
        bench.gate.setQuiet(false)
        #expect(bench.gate.released == [.overdue])
        await bench.announcer.releaseTaking?.value
        #expect(bench.world.moments == [reviewPullRequest])
        bench.gate.setQuiet(true)
        bench.gate.setQuiet(false)
        await bench.announcer.releaseTaking?.value
        #expect(bench.world.moments == [reviewPullRequest])
    }

    @Test func aHeldTaskCompletedBeforeReleaseIsDropped() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        bench.world.open = [boardTask(12, dueTime: halfPastTwo), boardTask(13, title: "Write notes", dueTime: halfPastTwo)]
        await bench.armed()
        bench.gate.setQuiet(true)
        try await bench.wake(hour: 14, minute: 31)
        bench.world.open = [boardTask(12, dueTime: halfPastTwo)]
        try await bench.released(hour: 15, minute: 10)
        #expect(bench.world.moments == [reviewPullRequest])
    }

    @Test func everyHeldTaskCompletedBeforeReleaseAnnouncesNothing() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        await bench.armed()
        bench.gate.setQuiet(true)
        try await bench.wake(hour: 14, minute: 31)
        bench.world.open = []
        try await bench.released(hour: 15, minute: 10)
        #expect(bench.world.moments == [])
    }

    @Test func theOverdueHoldDoesNotStealTheRibbonsRelease() async throws {
        let bench = try OverdueBench(hour: 14, minute: 29)
        await bench.armed()
        bench.gate.setQuiet(true)
        #expect(bench.gate.admit(.ribbon) == .held)
        try await bench.wake(hour: 14, minute: 31)
        try await bench.released(hour: 15, minute: 10)
        #expect(bench.world.moments == [reviewPullRequest])
        #expect(bench.gate.claimRelease(.ribbon))
        #expect(!bench.gate.claimRelease(.overdue))
    }

    @Test func withTheFlagOffNothingIsCountedOrAnnounced() async throws {
        let bench = try OverdueBench(hour: 14, minute: 0)
        bench.world.isFlagOn = false
        bench.world.reminders = [ReminderFixtures.task(number: 13, dueDate: today, dueTime: WallTime(hour: 14, minute: 45), reminders: [.atTime])]
        await bench.armed()
        #expect(bench.pause.durations == [.seconds(45 * secondsPerMinute)])
        try await bench.wake(hour: 14, minute: 45)
        #expect(bench.announcer.overdueCount == 0)
        #expect(bench.world.moments == [])
    }

    @Test func remindersKeepTheirOwnRules() async throws {
        let bench = try OverdueBench(hour: 14, minute: 0)
        bench.world.reminders = [ReminderFixtures.task(number: 13, dueDate: today, dueTime: WallTime(hour: 14, minute: 31), reminders: [.atTime])]
        await bench.armed()
        bench.gate.setQuiet(true)
        try await bench.wake(hour: 14, minute: 31)
        #expect(bench.world.reminded == [])
        #expect(bench.world.moments == [])
        try await bench.released(hour: 15, minute: 10)
        #expect(bench.world.reminded == [])
        #expect(bench.world.moments == [reviewPullRequest])
    }

    @Test func aReminderAndACrossingAtTheSameInstantAreBothAnnounced() async throws {
        let bench = try OverdueBench(hour: 14, minute: 0)
        bench.world.reminders = [ReminderFixtures.task(number: 13, dueDate: today, dueTime: WallTime(hour: 14, minute: 31), reminders: [.atTime])]
        await bench.armed()
        try await bench.wake(hour: 14, minute: 31)
        #expect(bench.world.reminded.map(\.key.number) == [13])
        #expect(bench.world.moments == [reviewPullRequest])
    }
}
