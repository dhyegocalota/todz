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
        day = .today
        time = nil
        isOverdue = false
        self.today = today
    }
}
