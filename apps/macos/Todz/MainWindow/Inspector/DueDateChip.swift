import SwiftUI
import TodzKit

private let dueSymbol = "calendar"

struct DueDateChip: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model
    @State private var pickedDate: Date?

    var body: some View {
        Button(action: open) {
            ChipLabel(symbol: dueSymbol, text: text)
                .foregroundStyle(isOverdue ? AnyShapeStyle(Color.red) : AnyShapeStyle(.foreground))
                .chip()
        }
        .buttonStyle(.plain)
        .popover(isPresented: isPresented) {
            DueDatePopover(task: task, pickedDate: pickedDate, pick: pick, clear: clear)
        }
        .accessibilityLabel(InspectorCopy.due)
        .accessibilityValue(text)
    }

    private var phrase: DuePhrase? {
        guard let dueDate = task.task.dueDate else { return nil }
        return DuePhrase(dueDate: dueDate, dueTime: task.task.dueTime, today: model.today, wallTime: model.wallTime, isDayShown: true)
    }

    private var text: String {
        guard let phrase else { return InspectorCopy.noDueDate }
        return TaskRowCopy.due(phrase)
    }

    private var isOverdue: Bool {
        phrase?.isOverdue == true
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
