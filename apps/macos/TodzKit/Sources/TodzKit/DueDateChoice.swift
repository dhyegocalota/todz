private let tomorrowOffset = 1
private let nextWeekStart = RecurrenceWeekday.monday
private let daysInWeek = RecurrenceWeekday.allCases.count

public enum DueDateChoice: CaseIterable, Sendable {
    case today
    case tomorrow
    case tomorrowMorning
    case nextWeek

    public var dueTime: WallTime? {
        guard self == .tomorrowMorning else { return nil }
        return DueTimeChoices.defaultTime
    }

    public func dueTime(keeping currentTime: WallTime?) -> WallTime? {
        guard let dueTime else { return currentTime }
        return dueTime
    }

    public func isCurrent(dueDate currentDate: CalendarDate?, dueTime currentTime: WallTime?, today: CalendarDate) -> Bool {
        let isSameDate = dueDate(today: today) == currentDate
        let isSameTime = dueTime(keeping: currentTime) == currentTime
        return isSameDate && isSameTime
    }

    public static func marked(dueDate currentDate: CalendarDate?, dueTime currentTime: WallTime?, today: CalendarDate) -> DueDateChoice? {
        let current = allCases.filter { $0.isCurrent(dueDate: currentDate, dueTime: currentTime, today: today) }
        guard let timed = current.first(where: { $0.dueTime != nil }) else { return current.first }
        return timed
    }

    public func dueDate(today: CalendarDate) -> CalendarDate {
        switch self {
        case .today: today
        case .tomorrow, .tomorrowMorning: today.adding(days: tomorrowOffset)
        case .nextWeek: today.adding(days: Self.daysUntilNextWeek(from: today))
        }
    }

    private static func daysUntilNextWeek(from today: CalendarDate) -> Int {
        let daysPastStart = (today.weekday.calendarWeekday - nextWeekStart.calendarWeekday + daysInWeek) % daysInWeek
        return daysInWeek - daysPastStart
    }
}
