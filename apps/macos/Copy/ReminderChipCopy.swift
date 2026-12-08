import TodzKit

enum ReminderChipCopy {
    static var dueDate: String { Localized.text("Due date") }
    static var nextWeek: String { Localized.text("Next week") }
    static var custom: String { Localized.text("Custom") }
    static var customEllipsis: String { Localized.text("Custom…") }
    static var save: String { Localized.text("Save") }
    static var addTime: String { Localized.text("Add time") }
    static var removeTime: String { Localized.text("Remove time") }
    static var reminder: String { Localized.text("Reminder") }
    static var secondReminder: String { Localized.text("Second reminder") }
    static var none: String { Localized.text("None") }
    static var dueTime: String { Localized.text("Due time") }
    static var remindMe: String { Localized.text("Remind me") }
    static var setDueDateFirst: String { Localized.text("Set a due date first") }
    static var notificationsOff: String { Localized.text("Notifications are off for todz.") }
    static var openSystemSettings: String { Localized.text("Open System Settings") }
    static var reminderSet: String { Localized.text("Reminder set") }

    static func name(of choice: DueDateChoice) -> String {
        switch choice {
        case .today: MainWindowCopy.today
        case .tomorrow: MainWindowCopy.tomorrow
        case .tomorrowMorning: dayAtTime(day: MainWindowCopy.tomorrow, time: DayFormat.time(DueTimeChoices.defaultTime))
        case .nextWeek: nextWeek
        }
    }

    static func dayAtTime(day: String, time: String) -> String {
        Localized.text("\(day) at \(time)")
    }
}
