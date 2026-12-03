import Foundation

private let oneMinute: TimeInterval = 60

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
        crossings.filter { keys.contains($0.key) && $0.key.dueTime < wallTime }
    }

    private func isOverdue(_ boardTask: BoardTask) -> Bool {
        DueRule.isOverdue(dueDate: boardTask.task.dueDate, dueTime: boardTask.task.dueTime, today: today, wallTime: wallTime)
    }

    private func crossing(of boardTask: BoardTask) -> OverdueCrossing? {
        let task = boardTask.task
        guard task.dueDate == today, let dueTime = task.dueTime else { return nil }
        let key = OverdueKey(taskKey: TaskKey(projectIdentifier: boardTask.project.identifier, number: task.number), dueDate: today, dueTime: dueTime)
        let crossesAt = ReminderMoment.wallClockInstant(day: today, time: dueTime, timeZone: timeZone).addingTimeInterval(oneMinute)
        return OverdueCrossing(key: key, task: RibbonTask(number: task.number, title: task.title), crossesAt: crossesAt)
    }
}
