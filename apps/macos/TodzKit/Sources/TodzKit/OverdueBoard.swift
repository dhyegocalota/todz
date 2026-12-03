import Foundation

public struct OverdueBoard: Equatable, Sendable {
    public let today: CalendarDate
    private let open: [BoardTask]
    private let wallTime: WallTime
    private let timeZone: TimeZone

    public init(open: [BoardTask], today: CalendarDate, wallTime: WallTime, timeZone: TimeZone) {
        self.open = open.filter { $0.task.state == .open }
        self.today = today
        self.wallTime = wallTime
        self.timeZone = timeZone
    }

    public var overdueCount: Int {
        open.filter(isOverdue).count
    }

    public var crossings: [OverdueCrossing] {
        open.compactMap(crossing).sorted { lhs, rhs in
            guard lhs.crossesAt == rhs.crossesAt else { return lhs.crossesAt < rhs.crossesAt }
            return lhs.key.text < rhs.key.text
        }
    }

    public func nextCrossing(after instant: Date) -> Date? {
        crossings.first { $0.crossesAt > instant }?.crossesAt
    }

    public func due(at instant: Date, excluding announced: Set<String>) -> [OverdueCrossing] {
        crossings.filter { crossing in
            let isPast = crossing.crossesAt <= instant
            let isWithinCatchUp = instant.timeIntervalSince(crossing.crossesAt) <= ReminderAnnouncer.catchUpWindow
            return isPast && isWithinCatchUp && !announced.contains(crossing.key.text)
        }
    }

    public func stillOverdue(_ keys: Set<OverdueKey>) -> [OverdueCrossing] {
        crossings.filter { crossing in
            let isOverdue = DueRule.isOverdue(dueDate: crossing.key.dueDate, dueTime: crossing.key.dueTime, today: today, wallTime: wallTime)
            return keys.contains(crossing.key) && isOverdue
        }
    }

    private func isOverdue(_ boardTask: BoardTask) -> Bool {
        DueRule.isOverdue(dueDate: boardTask.task.dueDate, dueTime: boardTask.task.dueTime, today: today, wallTime: wallTime)
    }

    private func crossing(of boardTask: BoardTask) -> OverdueCrossing? {
        let task = boardTask.task
        let isDueTodayOrYesterday = task.dueDate == today || task.dueDate == today.adding(days: -1)
        guard let dueDate = task.dueDate, isDueTodayOrYesterday, let dueTime = task.dueTime else { return nil }
        let key = OverdueKey(taskKey: TaskKey(projectIdentifier: boardTask.project.identifier, number: task.number), dueDate: dueDate, dueTime: dueTime)
        let crossesAt = OverdueInstant.of(day: dueDate, time: dueTime, timeZone: timeZone)
        return OverdueCrossing(key: key, task: RibbonTask(number: task.number, title: task.title), crossesAt: crossesAt)
    }
}
