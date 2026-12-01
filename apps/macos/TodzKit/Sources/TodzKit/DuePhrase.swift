private let tomorrowOffset = 1

public enum DueDay: Equatable, Sendable {
    case today
    case tomorrow
    case other(CalendarDate)
}

public struct DuePhrase: Equatable, Sendable {
    public let day: DueDay?
    public let time: WallTime?
    public let isOverdue: Bool
    public let today: CalendarDate

    public init(dueDate: CalendarDate, dueTime: WallTime?, today: CalendarDate, wallTime: WallTime, isDayShown: Bool) {
        day = isDayShown ? Self.day(of: dueDate, today: today) : nil
        time = dueTime
        isOverdue = DueRule.isOverdue(dueDate: dueDate, dueTime: dueTime, today: today, wallTime: wallTime)
        self.today = today
    }

    private static func day(of dueDate: CalendarDate, today: CalendarDate) -> DueDay {
        guard dueDate != today else { return .today }
        guard dueDate != today.adding(days: tomorrowOffset) else { return .tomorrow }
        return .other(dueDate)
    }
}
