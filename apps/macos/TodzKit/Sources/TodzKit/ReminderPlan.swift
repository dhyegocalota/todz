import Foundation

private let reminderPrefix = "reminder"
private let snoozePrefix = "snooze"
private let separator: Character = "."
private let snoozePartCount = 3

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

    static func isSooner(_ lhs: PlannedReminder, _ rhs: PlannedReminder) -> Bool {
        guard lhs.fireAt == rhs.fireAt else { return lhs.fireAt < rhs.fireAt }
        return lhs.identifier < rhs.identifier
    }
}

public enum ReminderIdentifier {
    public static func reminder(key: TaskKey, preset: ReminderPreset) -> String {
        [reminderPrefix, key.projectIdentifier, String(key.number), preset.rawValue].joined(separator: String(separator))
    }

    public static func snooze(key: TaskKey) -> String {
        [snoozePrefix, key.projectIdentifier, String(key.number)].joined(separator: String(separator))
    }

    public static func snoozedKey(of identifier: String) -> TaskKey? {
        let parts = identifier.split(separator: separator, omittingEmptySubsequences: false).map(String.init)
        let isSnoozeShape = parts.count == snoozePartCount && parts[0] == snoozePrefix
        guard isSnoozeShape, let number = Int(parts[2]) else { return nil }
        return TaskKey(projectIdentifier: parts[1], number: number)
    }

    public static func isOwned(_ identifier: String) -> Bool {
        isReminder(identifier) || isSnooze(identifier)
    }

    static func isReminder(_ identifier: String) -> Bool {
        identifier.hasPrefix(reminderPrefix + String(separator))
    }

    static func isSnooze(_ identifier: String) -> Bool {
        identifier.hasPrefix(snoozePrefix + String(separator))
    }
}

public struct ReminderPlan: Equatable, Sendable {
    // NB ADR 0144: only the 48 soonest reminders stay pending, under the system's 64 per app.
    public static let maximumPending = 48

    public let reminders: [PlannedReminder]
    public let openTasks: Set<TaskKey>

    public init(tasks: [ReminderTask], timeZone: TimeZone) {
        let open = tasks.filter { $0.task.state == .open }
        openTasks = Set(open.map(\.key))
        reminders = open.flatMap { Self.planned($0, timeZone: timeZone) }.sorted(by: PlannedReminder.isSooner)
    }

    public func pending(now: Date) -> [PlannedReminder] {
        Array(reminders.filter { $0.fireAt > now }.prefix(Self.maximumPending))
    }

    public func nextMoment(after instant: Date) -> Date? {
        reminders.first { $0.fireAt > instant }?.fireAt
    }

    private static func planned(_ reminderTask: ReminderTask, timeZone: TimeZone) -> [PlannedReminder] {
        let task = reminderTask.task
        guard let dueDate = task.dueDate else { return [] }
        return task.reminders.compactMap { preset in
            let fireAt = ReminderMoment.instant(preset: preset, dueDate: dueDate, dueTime: task.dueTime, timeZone: timeZone)
            guard let fireAt else { return nil }
            return PlannedReminder(
                identifier: ReminderIdentifier.reminder(key: reminderTask.key, preset: preset),
                key: reminderTask.key,
                preset: preset,
                title: task.title,
                dueDate: dueDate,
                dueTime: task.dueTime,
                fireAt: fireAt,
                components: ReminderMoment.triggerComponents(of: fireAt, timeZone: timeZone)
            )
        }
    }
}
