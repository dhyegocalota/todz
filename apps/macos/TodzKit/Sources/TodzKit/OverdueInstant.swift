import Foundation

private let overdueDelay: TimeInterval = 60

public enum OverdueInstant {
    // NB ADR 0143: a timed task is overdue once its minute has passed, so the dot, the widgets and the moment share this one instant.
    public static func of(day: CalendarDate, time: WallTime, timeZone: TimeZone) -> Date {
        ReminderMoment.wallClockInstant(day: day, time: time, timeZone: timeZone).addingTimeInterval(overdueDelay)
    }
}
