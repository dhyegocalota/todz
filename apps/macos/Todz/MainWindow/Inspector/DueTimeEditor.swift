import SwiftUI
import TodzKit

struct DueTimeEditor: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack {
            if task.task.dueTime == nil {
                Button(ReminderChipCopy.addTime, action: addTime)
                    .disabled(because: task.task.dueDate == nil ? ReminderChipCopy.setDueDateFirst : nil)
            }
            if task.task.dueTime != nil {
                DatePicker(ReminderChipCopy.dueTime, selection: pickedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.stepperField)
                    .labelsHidden()
                Button(ReminderChipCopy.removeTime, action: remove)
            }
        }
    }

    private var pickedTime: Binding<Date> {
        Binding {
            shownTime.date(on: model.today, in: model.timeZone)
        } set: { picked in
            let dueTime = WallTime.now(in: model.timeZone, at: picked)
            guard dueTime != task.task.dueTime else { return }
            Task { await model.updateDueTime(task: task.key, dueTime: dueTime) }
        }
    }

    private var shownTime: WallTime {
        guard let dueTime = task.task.dueTime else { return DueTimeChoices.defaultTime }
        return dueTime
    }

    private func addTime() {
        Task { await model.updateDueTime(task: task.key, dueTime: DueTimeChoices.defaultTime) }
    }

    private func remove() {
        Task { await model.updateDueTime(task: task.key, dueTime: nil) }
    }
}
