import Foundation
import Testing
@testable import TodzKit

enum ReminderFixtures {
    static let projectIdentifier = "acme-inbox"
    static let dueDay = CalendarDate(year: 2026, month: 12, day: 4)
    static let halfPastTwo = WallTime(hour: 14, minute: 30)

    static func zone(_ identifier: String) throws -> TimeZone {
        try #require(TimeZone(identifier: identifier))
    }

    static func instant(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, in timeZone: TimeZone) throws -> Date {
        let components = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)
        return try #require(gregorianCalendar(in: timeZone).date(from: components))
    }

    static func task(
        number: Int,
        title: String = "Call the bank",
        dueDate: CalendarDate? = dueDay,
        dueTime: WallTime? = halfPastTwo,
        reminders: [ReminderPreset],
        state: TaskState = .open,
        projectIdentifier: String = projectIdentifier
    ) -> ReminderTask {
        var task = MutableTask(number: number, title: title, dueDate: dueDate, state: state)
        task.dueTime = dueTime
        task.reminders = reminders
        return ReminderTask(key: TaskKey(projectIdentifier: projectIdentifier, number: number), task: task.record)
    }
}
