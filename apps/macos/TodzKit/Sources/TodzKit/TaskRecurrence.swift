private let notImplementedDescription = "TaskRecurrence coding is not implemented"

public enum TaskRecurrence: Codable, Sendable, Equatable {
    case daily
    case weekdays
    case weekly(days: [RecurrenceWeekday])
    case monthly(day: Int)
    case everyNDays(interval: Int)

    public static let monthDays = 1...31
    public static let intervals = 1...365

    public static func weekly(on days: Set<RecurrenceWeekday>) -> TaskRecurrence {
        .daily
    }

    public static func weekly(onDayOf date: CalendarDate) -> TaskRecurrence {
        .daily
    }

    public static func monthly(onDayOf date: CalendarDate) -> TaskRecurrence {
        .daily
    }

    public var isValid: Bool {
        false
    }

    public init(from decoder: any Decoder) throws {
        throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: notImplementedDescription))
    }

    public func encode(to encoder: any Encoder) throws {
        throw EncodingError.invalidValue(self, EncodingError.Context(codingPath: encoder.codingPath, debugDescription: notImplementedDescription))
    }
}
