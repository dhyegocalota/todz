import Foundation

public enum ReminderMoment {
    public static func instant(preset: ReminderPreset, dueDate: CalendarDate, dueTime: WallTime?, timeZone: TimeZone) -> Date? {
        nil
    }

    public static func triggerComponents(of instant: Date, timeZone: TimeZone) -> DateComponents {
        DateComponents()
    }
}
