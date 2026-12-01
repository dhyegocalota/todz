private enum RecurrenceKind: String, Codable {
    case daily
    case weekdays
    case weekly
    case monthly
    case everyNDays = "every_n_days"
}

public enum TaskRecurrence: Codable, Sendable, Equatable {
    case daily
    case weekdays
    case weekly(days: [RecurrenceWeekday])
    case monthly(day: Int)
    case everyNDays(interval: Int)

    public static let monthDays = 1...31
    public static let intervals = 1...365

    enum CodingKeys: String, CodingKey {
        case kind
        case days
        case day
        case interval
    }

    public static func weekly(on days: Set<RecurrenceWeekday>) -> TaskRecurrence {
        .weekly(days: RecurrenceWeekday.allCases.filter(days.contains))
    }

    public static func weekly(onDayOf date: CalendarDate) -> TaskRecurrence {
        .weekly(days: [date.weekday])
    }

    public static func monthly(onDayOf date: CalendarDate) -> TaskRecurrence {
        .monthly(day: date.day)
    }

    public var isValid: Bool {
        switch self {
        case .daily, .weekdays: true
        case let .weekly(days): !days.isEmpty
        case let .monthly(day): Self.monthDays.contains(day)
        case let .everyNDays(interval): Self.intervals.contains(interval)
        }
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        switch try container.decode(RecurrenceKind.self, forKey: .kind) {
        case .daily:
            self = .daily
        case .weekdays:
            self = .weekdays
        case .weekly:
            self = .weekly(days: try container.decode([RecurrenceWeekday].self, forKey: .days))
        case .monthly:
            self = .monthly(day: try container.decode(Int.self, forKey: .day))
        case .everyNDays:
            self = .everyNDays(interval: try container.decode(Int.self, forKey: .interval))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .daily:
            try container.encode(RecurrenceKind.daily, forKey: .kind)
        case .weekdays:
            try container.encode(RecurrenceKind.weekdays, forKey: .kind)
        case let .weekly(days):
            try container.encode(RecurrenceKind.weekly, forKey: .kind)
            try container.encode(days, forKey: .days)
        case let .monthly(day):
            try container.encode(RecurrenceKind.monthly, forKey: .kind)
            try container.encode(day, forKey: .day)
        case let .everyNDays(interval):
            try container.encode(RecurrenceKind.everyNDays, forKey: .kind)
            try container.encode(interval, forKey: .interval)
        }
    }
}
