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
        fatalError("dueTime(keeping:) is not implemented")
    }

    public func isCurrent(dueDate currentDate: CalendarDate?, dueTime currentTime: WallTime?, today: CalendarDate) -> Bool {
        fatalError("isCurrent is not implemented")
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
