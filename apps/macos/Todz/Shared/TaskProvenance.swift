import Foundation
import TodzKit

enum TaskProvenance {
    static func addedLine(of task: BoardTask, timeZone: TimeZone) -> String {
        let time = DayFormat.moment(instant: task.task.createdAt, timeZone: timeZone)
        return task.task.createdBy.line(owner: InspectorCopy.byYou(time: time)) { InspectorCopy.viaClient(time: time, client: $0) }
    }
}
