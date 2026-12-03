import Foundation
import Observation

public struct ReminderAnnouncement: Equatable, Sendable {
    public let key: TaskKey
    public let title: String
    public let dueDate: CalendarDate
    public let dueTime: WallTime?
    public let preset: ReminderPreset

    init(_ reminder: PlannedReminder) {
        self.init(key: reminder.key, title: reminder.title, dueDate: reminder.dueDate, dueTime: reminder.dueTime, preset: reminder.preset)
    }

    init(key: TaskKey, title: String, dueDate: CalendarDate, dueTime: WallTime?, preset: ReminderPreset) {
        self.key = key
        self.title = title
        self.dueDate = dueDate
        self.dueTime = dueTime
        self.preset = preset
    }
}

private struct ReminderOccurrence: Hashable {
    let identifier: String
    let fireAt: Date

    init(_ reminder: PlannedReminder) {
        identifier = reminder.identifier
        fireAt = reminder.fireAt
    }
}

@MainActor @Observable public final class ReminderAnnouncer {
    // NB ADR 0144: a moment missed while the Mac slept is announced within 5 minutes, and a moment never seen ahead is never announced.
    static let catchUpWindow: TimeInterval = 5 * 60

    public private(set) var latest: ReminderAnnouncement?
    public private(set) var overdueCount = 0
    @ObservationIgnored var waiting: Task<Void, Never>?
    @ObservationIgnored var releaseTaking: Task<Void, Never>?
    @ObservationIgnored private var expected: Set<ReminderOccurrence> = []
    @ObservationIgnored private let gate: ProactiveGate
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let pause: (Duration) async throws -> Void
    @ObservationIgnored private let plan: () -> ReminderPlan
    @ObservationIgnored private let overdue: () -> OverdueBoard?
    @ObservationIgnored private let ledger: OverdueFlagPreference
    @ObservationIgnored private let announce: (ReminderAnnouncement) -> Void
    @ObservationIgnored private let announceOverdue: (OverdueMoment) -> Void

    public init(
        gate: ProactiveGate,
        now: @escaping () -> Date,
        pause: @escaping (Duration) async throws -> Void,
        plan: @escaping () -> ReminderPlan,
        overdue: @escaping () -> OverdueBoard?,
        ledger: OverdueFlagPreference,
        announce: @escaping (ReminderAnnouncement) -> Void,
        announceOverdue: @escaping (OverdueMoment) -> Void
    ) {
        self.gate = gate
        self.now = now
        self.pause = pause
        self.plan = plan
        self.overdue = overdue
        self.ledger = ledger
        self.announce = announce
        self.announceOverdue = announceOverdue
    }

    public func refresh() {
        waiting?.cancel()
        waiting = nil
        let instant = now()
        let current = plan()
        announceDue(current, at: instant)
        expected.formUnion(current.reminders.filter { $0.fireAt > instant }.map(ReminderOccurrence.init))
        guard let next = current.nextMoment(after: instant) else { return }
        waiting = Task { [weak self] in
            await self?.wait(seconds: next.timeIntervalSince(instant))
        }
    }

    private func wait(seconds: TimeInterval) async {
        do {
            try await pause(.seconds(seconds))
            try Task.checkCancellation()
        } catch {
            return
        }
        refresh()
    }

    private func announceDue(_ current: ReminderPlan, at instant: Date) {
        let due = current.reminders.filter { isDue($0, at: instant) }
        expected.subtract(due.map(ReminderOccurrence.init))
        expected = expected.filter { instant.timeIntervalSince($0.fireAt) <= Self.catchUpWindow }
        guard !gate.isQuiet else { return }
        due.map(ReminderAnnouncement.init).forEach { announcement in
            latest = announcement
            announce(announcement)
        }
    }

    private func isDue(_ reminder: PlannedReminder, at instant: Date) -> Bool {
        let isPast = reminder.fireAt <= instant
        let isWithinCatchUp = instant.timeIntervalSince(reminder.fireAt) <= Self.catchUpWindow
        return isPast && isWithinCatchUp && expected.contains(ReminderOccurrence(reminder))
    }
}
