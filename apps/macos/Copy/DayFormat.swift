import Foundation
import TodzKit

private let timeReferenceDay = CalendarDate(year: 2001, month: 1, day: 1)

enum DayFormat {
    static func full(day: CalendarDate, timeZone: TimeZone) -> String {
        day.start(in: timeZone).formatted(Date.FormatStyle(date: .complete, time: .omitted, locale: Localized.locale, timeZone: timeZone))
    }

    static func weekdayAndDay(day: CalendarDate, timeZone: TimeZone) -> String {
        day.start(in: timeZone).formatted(Date.FormatStyle(locale: Localized.locale, timeZone: timeZone).weekday(.wide).day())
    }

    static func shortWeekdayAndDay(day: CalendarDate, timeZone: TimeZone) -> String {
        day.start(in: timeZone).formatted(Date.FormatStyle(locale: Localized.locale, timeZone: timeZone).weekday(.abbreviated).day())
    }

    static func short(day: CalendarDate, today: CalendarDate, timeZone: TimeZone) -> String {
        let dayAndMonth = Date.FormatStyle(locale: Localized.locale, timeZone: timeZone).day().month(.abbreviated)
        let isThisYear = day.year == today.year
        let style = isThisYear ? dayAndMonth : dayAndMonth.year()
        return day.start(in: timeZone).formatted(style)
    }

    static func moment(instant: Date, timeZone: TimeZone) -> String {
        instant.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: Localized.locale, timeZone: timeZone))
    }

    static func time(_ wallTime: WallTime) -> String {
        wallTime.date(on: timeReferenceDay, in: .gmt).formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: Localized.locale, timeZone: .gmt))
    }
}
