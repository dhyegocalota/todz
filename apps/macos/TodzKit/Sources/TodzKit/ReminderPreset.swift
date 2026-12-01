public enum ReminderKind: Sendable, Equatable {
    case timed
    case allDay
}

// NB ADR 0143: reminders are Calendar's presets, at most two, of the kind the task's due has.
public enum ReminderPreset: String, Codable, Sendable, CaseIterable, Hashable {
    case atTime = "at_time"
    case fiveMinutesBefore = "5_minutes_before"
    case tenMinutesBefore = "10_minutes_before"
    case fifteenMinutesBefore = "15_minutes_before"
    case thirtyMinutesBefore = "30_minutes_before"
    case oneHourBefore = "1_hour_before"
    case twoHoursBefore = "2_hours_before"
    case oneDayBefore = "1_day_before"
    case twoDaysBefore = "2_days_before"
    case onTheDayAtNine = "on_the_day_at_9"
    case oneDayBeforeAtNine = "1_day_before_at_9"
    case twoDaysBeforeAtNine = "2_days_before_at_9"
    case oneWeekBeforeAtNine = "1_week_before_at_9"

    public static let maximumCount = 2

    public var kind: ReminderKind {
        switch self {
        case .atTime, .fiveMinutesBefore, .tenMinutesBefore, .fifteenMinutesBefore, .thirtyMinutesBefore, .oneHourBefore,
            .twoHoursBefore, .oneDayBefore, .twoDaysBefore:
            .timed
        case .onTheDayAtNine, .oneDayBeforeAtNine, .twoDaysBeforeAtNine, .oneWeekBeforeAtNine:
            .allDay
        }
    }

    public static func presets(of kind: ReminderKind) -> [ReminderPreset] {
        allCases.filter { $0.kind == kind }
    }
}
