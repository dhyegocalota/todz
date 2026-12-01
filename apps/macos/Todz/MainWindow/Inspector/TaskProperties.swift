import SwiftUI
import TodzKit

struct TaskProperties: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        Grid(alignment: .leadingFirstTextBaseline) {
            GridRow {
                label(InspectorCopy.project)
                HStack {
                    Text(task.project.name)
                    TaskMoveMenu(key: task.key, model: model) { Text(AddFlowCopy.moveTo).chip() }
                        .menuStyle(.button)
                        .buttonStyle(.plain)
                        .menuIndicator(.hidden)
                        .fixedSize()
                }
            }
            GridRow {
                label(InspectorCopy.due)
                HStack {
                    DueDateChip(task: task)
                    ReminderChip(task: task)
                }
            }
            GridRow {
                label(RecurrenceCopy.repeatTitle)
                RecurrencePicker(task: task)
            }
            GridRow {
                label(InspectorCopy.added)
                Text(addedLine)
            }
            if let completedAt = task.task.completedAt {
                GridRow {
                    label(InspectorCopy.completed)
                    Text(DayFormat.moment(instant: completedAt, timeZone: model.timeZone))
                }
            }
        }
        .font(.callout)
    }

    private var addedLine: String {
        TaskProvenance.addedLine(of: task, timeZone: model.timeZone)
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .foregroundStyle(.secondary)
            .gridColumnAlignment(.trailing)
    }
}
