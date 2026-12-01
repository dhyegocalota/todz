import Foundation

public struct PendingReminder: Equatable, Sendable {
    public let identifier: String
    public let title: String
    public let dueDate: CalendarDate?
    public let dueTime: WallTime?
    public let components: DateComponents

    public init(identifier: String, title: String, dueDate: CalendarDate?, dueTime: WallTime?, components: DateComponents) {
        self.identifier = identifier
        self.title = title
        self.dueDate = dueDate
        self.dueTime = dueTime
        self.components = components
    }
}

// NB ADR 0144: a reconcile touches only todz reminders and snoozes, replaces what changed and never adds a duplicate.
public struct ReminderReconcile: Equatable, Sendable {
    public let removals: [String]
    public let additions: [PlannedReminder]

    public init(wanted: [PlannedReminder], pending: [PendingReminder], openTasks: Set<TaskKey>) {
        let wantedByIdentifier = Dictionary(wanted.map { ($0.identifier, $0) }, uniquingKeysWith: { first, _ in first })
        let stale = pending.filter { candidate in
            guard ReminderIdentifier.isOwned(candidate.identifier) else { return false }
            return !Self.isCurrent(candidate, wanted: wantedByIdentifier[candidate.identifier], openTasks: openTasks)
        }
        let staleIdentifiers = Set(stale.map(\.identifier))
        let keptIdentifiers = Set(pending.map(\.identifier)).subtracting(staleIdentifiers)
        removals = stale.map(\.identifier)
        additions = wanted.filter { !keptIdentifiers.contains($0.identifier) }
    }

    public var isEmpty: Bool {
        removals.isEmpty && additions.isEmpty
    }

    private static func isCurrent(_ candidate: PendingReminder, wanted: PlannedReminder?, openTasks: Set<TaskKey>) -> Bool {
        guard ReminderIdentifier.isSnooze(candidate.identifier) else { return wanted?.pending == candidate }
        guard let key = ReminderIdentifier.snoozedKey(of: candidate.identifier) else { return false }
        return openTasks.contains(key)
    }
}
