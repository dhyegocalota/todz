import SwiftUI
import TodzKit

struct TaskScheduleMenus: View {
    let task: BoardTask
    let model: AppModel
    let pickCustomDue: () -> Void

    var body: some View {
        Menu(ReminderChipCopy.dueDate) {
            ForEach(DueDateChoice.allCases, id: \.self) { choice in
                Button(ReminderChipCopy.name(of: choice)) { apply(choice) }
                    .disabled(choice.isCurrent(dueDate: task.task.dueDate, dueTime: task.task.dueTime, today: model.today))
            }
            Button(ReminderChipCopy.customEllipsis, action: pickCustomDue)
            Divider()
            Button(ReminderChipCopy.removeTime) { setDueTime(nil) }
                .disabled(task.task.dueTime == nil)
            Button(MenuBarCopy.noDate) { setDueDate(nil) }
                .disabled(!hasDueDate)
        }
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

    private func apply(_ choice: DueDateChoice) {
        let dueDate = choice.dueDate(today: model.today)
        let dueTime = choice.dueTime(keeping: task.task.dueTime)
        Task { await model.updateDue(task: task.key, dueDate: dueDate, dueTime: dueTime) }
    }

    private func setDueDate(_ dueDate: CalendarDate?) {
        Task { await model.updateDueDate(task: task.key, dueDate: dueDate) }
    }

    private func setDueTime(_ dueTime: WallTime?) {
        Task { await model.updateDueTime(task: task.key, dueTime: dueTime) }
    }

    private func setReminders(_ reminders: [ReminderPreset]) {
        Task { await model.updateReminders(task: task.key, reminders: reminders) }
    }
}
