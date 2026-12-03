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
        ""
    }
}
