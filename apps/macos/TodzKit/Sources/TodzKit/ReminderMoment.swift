import Foundation

private let allDayTime = WallTime(hour: 9, minute: 0)
private let triggerUnits: Set<Calendar.Component> = [.year, .month, .day, .hour, .minute]
private let oneSecond: TimeInterval = 1
private let settingFailure = "a Gregorian day always has a next matching wall-clock time"

private struct ReminderOffset {
    let days: Int
    let minutes: Int
}

private func offset(of preset: ReminderPreset) -> ReminderOffset {
    switch preset {
    case .atTime, .onTheDayAtNine: ReminderOffset(days: 0, minutes: 0)
    case .fiveMinutesBefore: ReminderOffset(days: 0, minutes: 5)
    case .tenMinutesBefore: ReminderOffset(days: 0, minutes: 10)
    case .fifteenMinutesBefore: ReminderOffset(days: 0, minutes: 15)
    case .thirtyMinutesBefore: ReminderOffset(days: 0, minutes: 30)
    case .oneHourBefore: ReminderOffset(days: 0, minutes: 60)
    case .twoHoursBefore: ReminderOffset(days: 0, minutes: 120)
    case .oneDayBefore, .oneDayBeforeAtNine: ReminderOffset(days: 1, minutes: 0)
    case .twoDaysBefore, .twoDaysBeforeAtNine: ReminderOffset(days: 2, minutes: 0)
    case .oneWeekBeforeAtNine: ReminderOffset(days: 7, minutes: 0)
    }
}

public enum ReminderMoment {
    public static func instant(preset: ReminderPreset, dueDate: CalendarDate, dueTime: WallTime?, timeZone: TimeZone) -> Date? {
        let presetOffset = offset(of: preset)
        let day = dueDate.adding(days: -presetOffset.days)
        switch preset.kind {
        case .timed:
            guard let dueTime else { return nil }
            let anchor = wallClockInstant(day: day, time: dueTime, timeZone: timeZone)
            return gregorianCalendar(in: timeZone).date(byAdding: .minute, value: -presetOffset.minutes, to: anchor)
        case .allDay:
            guard dueTime == nil else { return nil }
            return wallClockInstant(day: day, time: allDayTime, timeZone: timeZone)
        }
    }

    public static func triggerComponents(of instant: Date, timeZone: TimeZone) -> DateComponents {
        gregorianCalendar(in: timeZone).dateComponents(triggerUnits, from: instant)
    }

    // NB ADR 0144: a wall-clock time a spring-forward skips fires at the next time that exists, and a repeated one at its first occurrence.
    private static func wallClockInstant(day: CalendarDate, time: WallTime, timeZone: TimeZone) -> Date {
        let instant = gregorianCalendar(in: timeZone).nextDate(
            after: day.start(in: timeZone).addingTimeInterval(-oneSecond),
            matching: DateComponents(hour: time.hour, minute: time.minute, second: 0),
            matchingPolicy: .nextTimePreservingSmallerComponents,
            repeatedTimePolicy: .first,
            direction: .forward
        )
        guard let instant else { preconditionFailure(settingFailure) }
        return instant
    }
}
