private let prefix = "overdue"
private let separator = "."
private let timeSeparator = "T"

public struct OverdueKey: Hashable, Sendable {
    public let taskKey: TaskKey
    public let dueDate: CalendarDate
    public let dueTime: WallTime

    public init(taskKey: TaskKey, dueDate: CalendarDate, dueTime: WallTime) {
        self.taskKey = taskKey
        self.dueDate = dueDate
        self.dueTime = dueTime
    }

    public var text: String {
        let instant = dueDate.text + timeSeparator + dueTime.text
        return [prefix, taskKey.projectIdentifier, String(taskKey.number), instant].joined(separator: separator)
    }
}
