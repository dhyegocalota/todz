import Foundation
import TodzKit

struct WidgetDay {
    let day: CalendarDate
    let wallTime: WallTime
    let timeZone: TimeZone

    func isOverdue(_ task: WidgetSnapshotTask) -> Bool {
        task.isPastDue(on: day, at: wallTime)
    }

    func dueText(of task: WidgetSnapshotTask) -> String? {
        guard let dueDate = task.dueDate else { return nil }
        guard task.dueTime == nil else {
            return TaskRowCopy.due(DuePhrase(dueDate: dueDate, dueTime: task.dueTime, today: day, wallTime: wallTime, isDayShown: true))
        }
        guard task.isOverdue else { return WidgetCopy.dueToday }
        return TaskRowCopy.overdue(date: DayFormat.short(day: dueDate, today: day, timeZone: timeZone))
    }
}
