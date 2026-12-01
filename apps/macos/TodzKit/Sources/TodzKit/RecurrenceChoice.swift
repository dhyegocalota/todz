public enum RecurrenceChoice: CaseIterable, Sendable, Hashable {
    case never
    case daily
    case weekdays
    case weekly
    case monthly
    case everyNDays

    public static let defaultInterval = 2

    public init(_ recurrence: TaskRecurrence?) {
        switch recurrence {
        case nil: self = .never
        case .daily?: self = .daily
        case .weekdays?: self = .weekdays
        case .weekly?: self = .weekly
        case .monthly?: self = .monthly
        case .everyNDays?: self = .everyNDays
        }
    }

    public func recurrence(referenceDate: CalendarDate) -> TaskRecurrence? {
        switch self {
        case .never: nil
        case .daily: .daily
        case .weekdays: .weekdays
        case .weekly: .weekly(onDayOf: referenceDate)
        case .monthly: .monthly(onDayOf: referenceDate)
        case .everyNDays: .everyNDays(interval: Self.defaultInterval)
        }
    }
}

extension TaskRecurrence {
    public func togglingDay(_ day: RecurrenceWeekday) -> TaskRecurrence {
        guard case let .weekly(days) = self else { return self }
        let toggled = days.contains(day) ? Set(days).subtracting([day]) : Set(days).union([day])
        guard !toggled.isEmpty else { return self }
        return .weekly(on: toggled)
    }
}
