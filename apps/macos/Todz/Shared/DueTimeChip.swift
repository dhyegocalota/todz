import SwiftUI
import TodzKit

private let dueTimeSymbol = "clock"

struct DueTimeChip: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model
    @State private var isPresented = false

    var body: some View {
        Button(action: open) {
            ChipContent(symbol: dueTimeSymbol, text: text)
        }
        .buttonStyle(.chip)
        .disabled(because: task.task.dueDate == nil ? ReminderChipCopy.setDueDateFirst : nil)
        .popover(isPresented: $isPresented) {
            DueTimePopover(task: task)
        }
        .accessibilityLabel(ReminderChipCopy.dueTime)
        .accessibilityValue(text)
    }

    private var text: String {
        guard let dueTime = task.task.dueTime else { return ReminderChipCopy.addTime }
        return DayFormat.time(dueTime)
    }

    private func open() {
        isPresented = true
        guard task.task.dueTime == nil else { return }
        Task { await model.updateDueTime(task: task.key, dueTime: DueTimeChoices.defaultTime) }
    }
}

struct DueTimePopover: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack {
            DatePicker(ReminderChipCopy.dueTime, selection: pickedTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.graphical)
                .labelsHidden()
            Button(ReminderChipCopy.removeTime, action: remove)
                .disabled(task.task.dueTime == nil)
        }
        .padding()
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

    private func remove() {
        Task { await model.updateDueTime(task: task.key, dueTime: nil) }
    }
}
