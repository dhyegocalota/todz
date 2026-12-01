private let fewestWorkspacesToTag = 2

public struct MenuBarRowMeta: Equatable, Sendable {
    public let due: DuePhrase?
    public let hasReminders: Bool
    public let projectName: String?
    public let workspaceName: String?

    public init(task: BoardTask, today: CalendarDate, wallTime: WallTime, shownWorkspaceCount: Int) {
        let record = task.task
        let isOverdue = DueRule.isOverdue(dueDate: record.dueDate, dueTime: record.dueTime, today: today, wallTime: wallTime)
        let isSaid = isOverdue || record.dueTime != nil
        due = isSaid ? record.dueDate.map { DuePhrase(dueDate: $0, dueTime: record.dueTime, today: today, wallTime: wallTime, isDayShown: true) } : nil
        hasReminders = !record.reminders.isEmpty
        projectName = task.project.isInbox ? nil : task.project.name
        workspaceName = shownWorkspaceCount >= fewestWorkspacesToTag ? task.workspaceName : nil
    }

    public var hasSubline: Bool {
        due != nil || hasReminders || projectName != nil || workspaceName != nil
    }

    public var isEmpty: Bool {
        !hasSubline
    }
}
