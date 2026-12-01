import Foundation

private let dateFailure = "a wall-clock time on a calendar date always has an instant"

extension WallTime {
    public func date(on day: CalendarDate, in timeZone: TimeZone) -> Date {
        let components = DateComponents(year: day.year, month: day.month, day: day.day, hour: hour, minute: minute)
        guard let instant = gregorianCalendar(in: timeZone).date(from: components) else { preconditionFailure(dateFailure) }
        return instant
    }
}
