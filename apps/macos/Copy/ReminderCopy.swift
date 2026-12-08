import TodzKit

private let allDayReminderTime = WallTime(hour: 9, minute: 0)
private let emptyDueFailure = "a notification body says a day, a time or both"

enum ReminderCopy {
    static var done: String { Localized.text("Done") }
    static var snooze: String { Localized.text("Snooze 10 minutes") }

    static func dayAtTime(day: String, time: String) -> String {
        Localized.text("\(day) at \(time)")
    }

    static func notificationBody(due: DuePhrase) -> String {
        let day = due.day.map { TaskRowCopy.dayText($0, today: due.today) }
        let time = due.time.map(DayFormat.time)
        switch (day, time) {
        case let (day?, time?): return dayAtTime(day: day, time: time)
        case let (day?, nil): return day
        case let (nil, time?): return time
        case (nil, nil): preconditionFailure(emptyDueFailure)
        }
    }

    static func ribbonLine(time: WallTime?, title: String) -> String {
        line(time: time, title: title)
    }

    static func notchLine(time: WallTime?, title: String) -> String {
        line(time: time, title: title)
    }

    static func name(of preset: ReminderPreset) -> String {
        let nine = DayFormat.time(allDayReminderTime)
        switch preset {
        case .atTime: return Localized.text("At time of event")
        case .fiveMinutesBefore: return Localized.text("5 minutes before")
        case .tenMinutesBefore: return Localized.text("10 minutes before")
        case .fifteenMinutesBefore: return Localized.text("15 minutes before")
        case .thirtyMinutesBefore: return Localized.text("30 minutes before")
        case .oneHourBefore: return Localized.text("1 hour before")
        case .twoHoursBefore: return Localized.text("2 hours before")
        case .oneDayBefore: return Localized.text("1 day before")
        case .twoDaysBefore: return Localized.text("2 days before")
        case .onTheDayAtNine: return Localized.text("On the day at \(nine)")
        case .oneDayBeforeAtNine: return Localized.text("1 day before at \(nine)")
        case .twoDaysBeforeAtNine: return Localized.text("2 days before at \(nine)")
        case .oneWeekBeforeAtNine: return Localized.text("1 week before at \(nine)")
        }
    }

    private static func line(time: WallTime?, title: String) -> String {
        guard let time else { return title }
        return "\(DayFormat.time(time)) · \(title)"
    }
}
