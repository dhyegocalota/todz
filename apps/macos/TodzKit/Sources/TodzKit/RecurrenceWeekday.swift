public enum RecurrenceWeekday: String, Codable, Sendable, CaseIterable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    public var calendarWeekday: Int {
        switch self {
        case .sunday: 1
        case .monday: 2
        case .tuesday: 3
        case .wednesday: 4
        case .thursday: 5
        case .friday: 6
        case .saturday: 7
        }
    }

    init?(calendarWeekday: Int) {
        guard let weekday = Self.allCases.first(where: { $0.calendarWeekday == calendarWeekday }) else { return nil }
        self = weekday
    }
}
