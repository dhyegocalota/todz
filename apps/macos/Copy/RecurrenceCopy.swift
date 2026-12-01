import Foundation
import TodzKit

enum RecurrenceCopy {
    static var repeatTitle: String { Localized.text("Repeat") }
    static var never: String { Localized.text("Never") }
    static var everyDay: String { Localized.text("Every day") }
    static var everyWeekday: String { Localized.text("Every weekday") }
    static var everyWeek: String { Localized.text("Every week") }
    static var everyMonth: String { Localized.text("Every month") }
    static var everyFewDays: String { Localized.text("Every N days") }

    static func title(of choice: RecurrenceChoice) -> String {
        switch choice {
        case .never: never
        case .daily: everyDay
        case .weekdays: everyWeekday
        case .weekly: everyWeek
        case .monthly: everyMonth
        case .everyNDays: everyFewDays
        }
    }

    static func summary(of recurrence: TaskRecurrence?) -> String {
        switch recurrence {
        case nil: never
        case .daily?: everyDay
        case .weekdays?: everyWeekday
        case let .weekly(days)?: weekly(days: days)
        case let .monthly(day)?: Localized.text("Every month on day \(day)")
        case let .everyNDays(interval)?: Localized.text("Every \(interval) days")
        }
    }

    static func dayOfMonth(_ day: Int) -> String {
        Localized.text("Day \(day)")
    }

    static func shortName(of day: RecurrenceWeekday) -> String {
        calendar.shortWeekdaySymbols[day.calendarWeekday - 1]
    }

    static func name(of day: RecurrenceWeekday) -> String {
        calendar.weekdaySymbols[day.calendarWeekday - 1]
    }

    private static func weekly(days: [RecurrenceWeekday]) -> String {
        let names = days.map(shortName(of:)).formatted(.list(type: .and, width: .narrow).locale(Localized.locale))
        return Localized.text("Every week on \(names)")
    }

    private static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Localized.locale
        return calendar
    }
}
