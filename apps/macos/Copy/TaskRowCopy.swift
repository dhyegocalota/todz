import TodzKit

private let emptyPhraseFailure = "a due phrase says a day, a time or both"

enum TaskRowCopy {
    static var dueToday: String { Localized.text("Today") }
    static var dueTomorrow: String { Localized.text("Tomorrow") }
    static var pending: String { Localized.text("Not saved yet") }
    static var pendingHelp: String { Localized.text("Not saved yet. It gets its number once todz has it.") }

    static func overdue(date: String) -> String {
        Localized.text("Overdue · \(date)")
    }

    static func via(client: String) -> String {
        Localized.text("via \(client)")
    }

    static func completedVia(client: String) -> String {
        Localized.text("completed via \(client)")
    }

    static func shortId(number: Int) -> String {
        "T-\(number)"
    }

    static func due(_ phrase: DuePhrase) -> String {
        let said = said(phrase)
        guard phrase.isOverdue else { return said }
        return overdue(date: said)
    }

    static func dayText(_ day: DueDay, today: CalendarDate) -> String {
        switch day {
        case .today: dueToday
        case .tomorrow: dueTomorrow
        case let .other(date): DayFormat.short(day: date, today: today, timeZone: .gmt)
        }
    }

    private static func said(_ phrase: DuePhrase) -> String {
        let day = phrase.day.map { dayText($0, today: phrase.today) }
        let time = phrase.time.map(DayFormat.time)
        switch (day, time) {
        case let (day?, time?): return Localized.text("\(day) \(time)")
        case let (day?, nil): return day
        case let (nil, time?): return time
        case (nil, nil): preconditionFailure(emptyPhraseFailure)
        }
    }
}
