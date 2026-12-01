import SwiftUI
import TodzKit

private let spokenSeparator = ", "

struct TaskRow: View {
    let task: BoardTask
    let item: SidebarItem
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            TaskCheckbox(task: task, item: item)
            VStack(alignment: .leading) {
                TaskRowTitle(title: task.task.title, isDone: task.isDone)
                if !details.isEmpty {
                    TaskRowSubline(details: details)
                }
            }
            Spacer()
            if let recurrence = task.task.recurrence {
                RecurrenceGlyph(recurrence: recurrence)
            }
            Text(TaskRowCopy.shortId(number: task.task.number))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(task.task.title)
        .accessibilityValue(spokenValue)
        .accessibilityActions {
            Button(task.isDone ? MainWindowCopy.markNotDone : MainWindowCopy.markDone) {
                windowState.toggleDone(task: task.key, item: item, model: model)
            }
            if item.hasManualOrder {
                Button(MainWindowCopy.moveUp) {
                    Task { await model.move(task: task.key, direction: .up) }
                }
                Button(MainWindowCopy.moveDown) {
                    Task { await model.move(task: task.key, direction: .down) }
                }
            }
        }
    }

    private var details: TaskRowDetails {
        TaskRowDetails(task: task, item: item, today: model.today)
    }

    private var spokenValue: String {
        let spoken = details.spokenValue(state: spokenState, today: model.today, timeZone: model.timeZone)
        guard let recurrence = task.task.recurrence else { return spoken }
        return [spoken, RecurrenceCopy.summary(of: recurrence)].joined(separator: spokenSeparator)
    }

    private var spokenState: String {
        task.isDone ? AccessibilityCopy.rowValueDone : AccessibilityCopy.rowValueOpen
    }
}
