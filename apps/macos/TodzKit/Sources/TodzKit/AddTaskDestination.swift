public struct AddTaskDestination: Hashable, Sendable {
    public let projectIdentifier: String
    public let dueDate: CalendarDate?

    public init(projectIdentifier: String, dueDate: CalendarDate?) {
        self.projectIdentifier = projectIdentifier
        self.dueDate = dueDate
    }

    public var target: WriteTarget {
        .newTask(projectIdentifier: projectIdentifier)
    }
}
