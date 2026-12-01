import Foundation

private let weekdayFailure = "a Gregorian calendar date always has a weekday"

extension CalendarDate {
    public var weekday: RecurrenceWeekday {
        let calendarWeekday = gregorianCalendar(in: .gmt).component(.weekday, from: start(in: .gmt))
        guard let weekday = RecurrenceWeekday(calendarWeekday: calendarWeekday) else { preconditionFailure(weekdayFailure) }
        return weekday
    }
}
