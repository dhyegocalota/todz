import SwiftUI
import TodzKit

struct DueDatePicker: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model
    @State private var pickedDate: Date?

    var body: some View {
        Button(action: open) {
            if let dueDate = task.task.dueDate {
                DueLabel(phrase: DuePhrase(dueDate: dueDate, dueTime: nil, today: model.today, wallTime: model.wallTime, isDayShown: true))
            }
            if task.task.dueDate == nil {
                Text(InspectorCopy.noDueDate)
            }
        }
        .buttonStyle(.link)
        .popover(isPresented: isPresented) {
            DueDatePopover(pickedDate: pickedDate, hasDueDate: task.task.dueDate != nil, pick: pick, clear: clear)
        }
    }

    private var isPresented: Binding<Bool> {
        Binding {
            pickedDate != nil
        } set: { isShown in
            guard !isShown else { return }
            pickedDate = nil
        }
    }

    private func open() {
        guard let dueDate = task.task.dueDate else {
            pickedDate = model.today.start(in: model.timeZone)
            return
        }
        pickedDate = dueDate.start(in: model.timeZone)
    }

    private func pick(_ date: Date) {
        save(dueDate: CalendarDate.today(in: model.timeZone, at: date))
    }

    private func clear() {
        save(dueDate: nil)
    }

    private func save(dueDate: CalendarDate?) {
        pickedDate = nil
        guard dueDate != task.task.dueDate else { return }
        Task { await model.updateDueDate(task: task.key, dueDate: dueDate) }
    }
}
