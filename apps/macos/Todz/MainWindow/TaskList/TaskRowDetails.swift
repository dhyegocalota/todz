import Foundation
import TodzKit

private let spokenSeparator = ", "
private let tagSeparator = " · "

struct TaskRowDetails {
    let projectTag: String?
    let dueDate: CalendarDate?
    let dueTime: WallTime?
    let isDueDayShown: Bool
    let hasReminders: Bool
    let actor: String?

    init(task: BoardTask, item: SidebarItem, today: CalendarDate) {
        projectTag = Self.tag(workspaceName: task.workspaceName, projectName: item.isCrossProject ? task.project.name : nil)
        dueDate = task.task.dueDate
        dueTime = task.task.dueTime
        isDueDayShown = Self.isDayShown(task.task.dueDate, item: item, today: today)
        hasReminders = !task.task.reminders.isEmpty
        actor = Self.agentLine(task: task)
    }

    init(pendingTask: PendingTask, projectName: String?, workspaceName: String?, item: SidebarItem, today: CalendarDate) {
        projectTag = Self.tag(workspaceName: workspaceName, projectName: item.isCrossProject ? projectName : nil)
        dueDate = pendingTask.dueDate
        dueTime = nil
        isDueDayShown = Self.isDayShown(pendingTask.dueDate, item: item, today: today)
        hasReminders = false
        actor = nil
    }

    var isDueShown: Bool {
        dueDate != nil && (isDueDayShown || dueTime != nil)
    }

    var isEmpty: Bool {
        projectTag == nil && !isDueShown && !hasReminders && actor == nil
    }

    func phrase(today: CalendarDate, wallTime: WallTime) -> DuePhrase? {
        guard isDueShown, let dueDate else { return nil }
        return DuePhrase(dueDate: dueDate, dueTime: dueTime, today: today, wallTime: wallTime, isDayShown: isDueDayShown)
    }

    @MainActor func spokenValue(state: String, today: CalendarDate, wallTime: WallTime) -> String {
        let dueText = phrase(today: today, wallTime: wallTime).map(TaskRowCopy.due)
        let reminderText = hasReminders ? ReminderChipCopy.reminderSet : nil
        return [state, projectTag, dueText, reminderText, actor].compactMap { $0 }.joined(separator: spokenSeparator)
    }

    private static func tag(workspaceName: String?, projectName: String?) -> String? {
        let parts = [workspaceName, projectName].compactMap(\.self)
        guard !parts.isEmpty else { return nil }
        return parts.joined(separator: tagSeparator)
    }

    private static func isDayShown(_ dueDate: CalendarDate?, item: SidebarItem, today: CalendarDate) -> Bool {
        guard let dueDate else { return false }
        let isSaidByTheGroupHeader = item == .upcoming
        let isSaidByTheView = item == .today && dueDate == today
        return !isSaidByTheGroupHeader && !isSaidByTheView
    }

    private static func agentLine(task: BoardTask) -> String? {
        guard case let .agent(clientName) = task.task.createdBy else { return nil }
        return TaskRowCopy.via(client: clientName)
    }
}
