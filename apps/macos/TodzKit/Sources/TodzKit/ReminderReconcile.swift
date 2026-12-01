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

public struct ReminderReconcile: Equatable, Sendable {
    public let removals: [String]
    public let additions: [PlannedReminder]

    public init(wanted: [PlannedReminder], pending: [PendingReminder], openTasks: Set<TaskKey>) {
        removals = []
        additions = []
    }

    public var isEmpty: Bool {
        removals.isEmpty && additions.isEmpty
    }
}
