import Foundation

public struct ReminderTask: Equatable, Sendable {
    public let key: TaskKey
    public let task: TaskRecord

    public init(key: TaskKey, task: TaskRecord) {
        self.key = key
        self.task = task
    }
}

public struct PlannedReminder: Equatable, Sendable {
    public let identifier: String
    public let key: TaskKey
    public let preset: ReminderPreset
    public let title: String
    public let dueDate: CalendarDate
    public let dueTime: WallTime?
    public let fireAt: Date
    public let components: DateComponents

    public var pending: PendingReminder {
        PendingReminder(identifier: identifier, title: title, dueDate: dueDate, dueTime: dueTime, components: components)
    }
}

public enum ReminderIdentifier {
    public static func reminder(key: TaskKey, preset: ReminderPreset) -> String {
        ""
    }

    public static func snooze(key: TaskKey) -> String {
        ""
    }

    public static func snoozedKey(of identifier: String) -> TaskKey? {
        nil
    }

    public static func isOwned(_ identifier: String) -> Bool {
        false
    }
}

public struct ReminderPlan: Equatable, Sendable {
    public static let maximumPending = 48

    public let reminders: [PlannedReminder]
    public let openTasks: Set<TaskKey>

    public init(tasks: [ReminderTask], timeZone: TimeZone) {
        reminders = []
        openTasks = []
    }

    public func pending(now: Date) -> [PlannedReminder] {
        []
    }

    public func nextMoment(after instant: Date) -> Date? {
        nil
    }
}
