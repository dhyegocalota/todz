import Foundation
import Testing
@testable import TodzKit

private let secondsPerMinute: TimeInterval = 60
private let firstKey = TaskKey(projectIdentifier: ReminderFixtures.projectIdentifier, number: 1)

@MainActor private final class AnnouncerWorld {
    var tasks: [ReminderTask] = [ReminderFixtures.task(number: 1, reminders: [.atTime, .oneHourBefore])]
    private(set) var announced: [ReminderAnnouncement] = []

    func record(_ announcement: ReminderAnnouncement) {
        announced.append(announcement)
    }
}

@MainActor private struct AnnouncerBench {
    let gate = ProactiveGate(respectsFocus: true)
    let clock = HarnessClock()
    let pause = HeldPause()
    let world = AnnouncerWorld()
    let timeZone: TimeZone
    let announcer: ReminderAnnouncer

    init(hour: Int, minute: Int) throws {
        let timeZone = try ReminderFixtures.zone(harnessTimeZoneIdentifier)
        let domain = try EmptyDomain()
        self.timeZone = timeZone
        let clock = clock
        let pause = pause
        let world = world
        announcer = ReminderAnnouncer(
            gate: gate,
            now: { clock.now },
            pause: { try await pause.pause($0) },
            plan: { ReminderPlan(tasks: world.tasks, timeZone: timeZone) },
            overdue: { nil },
            ledger: OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name),
            announce: { world.record($0) },
            announceOverdue: { _ in }
        )
        try at(hour: hour, minute: minute)
    }

    func at(hour: Int, minute: Int) throws {
        clock.now = try ReminderFixtures.instant(2026, 12, 4, hour, minute, in: timeZone)
    }

    func armed(count: Int = 1) async {
        announcer.refresh()
        await pause.started(count: count)
    }

    func wake(hour: Int, minute: Int) async throws {
        try at(hour: hour, minute: minute)
        let waiting = announcer.waiting
        pause.release()
        await waiting?.value
    }
}

@MainActor @Suite struct ReminderAnnouncerTests {
    @Test func itWaitsUntilTheNextMoment() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        #expect(bench.pause.durations == [.seconds(30 * secondsPerMinute)])
        #expect(bench.world.announced == [])
    }

    @Test func itAnnouncesTheTaskAtItsMomentAndArmsTheNext() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        try await bench.wake(hour: 13, minute: 30)
        let expected = ReminderAnnouncement(
            key: firstKey, title: "Call the bank", dueDate: ReminderFixtures.dueDay, dueTime: ReminderFixtures.halfPastTwo, preset: .oneHourBefore)
        #expect(bench.world.announced == [expected])
        #expect(bench.announcer.latest == expected)
        #expect(bench.pause.durations.last == .seconds(60 * secondsPerMinute))
    }

    @Test func anAllDayReminderAnnouncesNoTime() async throws {
        let bench = try AnnouncerBench(hour: 8, minute: 0)
        bench.world.tasks = [ReminderFixtures.task(number: 1, dueTime: nil, reminders: [.onTheDayAtNine])]
        await bench.armed()
        try await bench.wake(hour: 9, minute: 0)
        #expect(bench.world.announced.map(\.dueTime) == [nil])
    }

    @Test func aMomentMissedWhileAsleepIsAnnouncedWithinFiveMinutes() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        try await bench.wake(hour: 13, minute: 35)
        #expect(bench.world.announced.map(\.preset) == [.oneHourBefore])
    }

    @Test func aMomentMissedByMoreThanFiveMinutesIsNotAnnounced() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        try await bench.wake(hour: 13, minute: 36)
        #expect(bench.world.announced == [])
    }

    @Test func aMomentAlreadyPastWhenFirstSeenIsNotAnnounced() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 31)
        await bench.armed()
        #expect(bench.world.announced == [])
        #expect(bench.pause.durations == [.seconds(59 * secondsPerMinute)])
    }

    @Test func aQuietFocusSkipsTheMomentAndNeverReplaysIt() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        bench.gate.setQuiet(true)
        try await bench.wake(hour: 13, minute: 30)
        bench.gate.setQuiet(false)
        try bench.at(hour: 13, minute: 31)
        bench.announcer.refresh()
        #expect(bench.world.announced == [])
    }

    @Test func aBoardChangeCancelsTheWaitAndArmsTheNewMoment() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        let firstWait = bench.announcer.waiting
        bench.world.tasks = [ReminderFixtures.task(number: 1, reminders: [.fifteenMinutesBefore])]
        await bench.armed(count: 2)
        await firstWait?.value
        #expect(bench.pause.durations == [.seconds(30 * secondsPerMinute), .seconds(75 * secondsPerMinute)])
    }

    @Test func aCompletedTaskIsNotAnnounced() async throws {
        let bench = try AnnouncerBench(hour: 13, minute: 0)
        await bench.armed()
        bench.world.tasks = []
        try await bench.wake(hour: 13, minute: 30)
        #expect(bench.world.announced == [])
    }

    @Test func nothingToAnnounceArmsNothing() async throws {
        let bench = try AnnouncerBench(hour: 15, minute: 0)
        bench.announcer.refresh()
        #expect(bench.announcer.waiting == nil)
        #expect(bench.pause.durations == [])
    }
}
