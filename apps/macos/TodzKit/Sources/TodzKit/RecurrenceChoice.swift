public enum RecurrenceChoice: CaseIterable, Sendable, Hashable {
    case never
    case daily
    case weekdays
    case weekly
    case monthly
    case everyNDays

    public static let defaultInterval = 2

    public init(_ recurrence: TaskRecurrence?) {
        self = .never
    }

    public func recurrence(referenceDate: CalendarDate) -> TaskRecurrence? {
        nil
    }
}

extension TaskRecurrence {
    public func togglingDay(_ day: RecurrenceWeekday) -> TaskRecurrence {
        self
    }
}
