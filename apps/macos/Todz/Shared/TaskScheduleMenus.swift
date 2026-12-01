import SwiftUI
import TodzKit

struct TaskScheduleMenus: View {
    let task: BoardTask
    let model: AppModel

    var body: some View {
        Menu(ReminderChipCopy.dueTime) {
            ForEach(DueTimeChoices.quickTimes, id: \.self) { dueTime in
                Button(DayFormat.time(dueTime)) { setDueTime(dueTime) }
            }
            Divider()
            Button(ReminderChipCopy.removeTime) { setDueTime(nil) }
                .disabled(task.task.dueTime == nil)
        }
        .disabled(!hasDueDate)
        Menu(ReminderChipCopy.remindMe) {
            Button(ReminderChipCopy.none) { setReminders([]) }
            ForEach(ReminderPreset.presets(of: kind), id: \.self) { preset in
                Button(ReminderCopy.name(of: preset)) { setReminders([preset]) }
            }
        }
        .disabled(!hasDueDate)
    }

    private var hasDueDate: Bool {
        task.task.dueDate != nil
    }

    private var kind: ReminderKind {
        task.task.dueTime == nil ? .allDay : .timed
    }

    private func setDueTime(_ dueTime: WallTime?) {
        Task { await model.updateDueTime(task: task.key, dueTime: dueTime) }
    }

    private func setReminders(_ reminders: [ReminderPreset]) {
        Task { await model.updateReminders(task: task.key, reminders: reminders) }
    }
}
