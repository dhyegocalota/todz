import Foundation
import Observation

public struct ReminderAnnouncement: Equatable, Sendable {
    public let key: TaskKey
    public let title: String
    public let dueDate: CalendarDate
    public let dueTime: WallTime?
    public let preset: ReminderPreset
}

@MainActor @Observable public final class ReminderAnnouncer {
    static let catchUpWindow: TimeInterval = 5 * 60

    public private(set) var latest: ReminderAnnouncement?
    @ObservationIgnored var waiting: Task<Void, Never>?
    @ObservationIgnored private let gate: ProactiveGate
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let pause: (Duration) async throws -> Void
    @ObservationIgnored private let plan: () -> ReminderPlan
    @ObservationIgnored private let announce: (ReminderAnnouncement) -> Void

    public init(
        gate: ProactiveGate,
        now: @escaping () -> Date,
        pause: @escaping (Duration) async throws -> Void,
        plan: @escaping () -> ReminderPlan,
        announce: @escaping (ReminderAnnouncement) -> Void
    ) {
        self.gate = gate
        self.now = now
        self.pause = pause
        self.plan = plan
        self.announce = announce
    }

    public func refresh() {
        waiting?.cancel()
        let pause = pause
        waiting = Task {
            do {
                try await pause(.zero)
            } catch {
                return
            }
        }
    }
}
