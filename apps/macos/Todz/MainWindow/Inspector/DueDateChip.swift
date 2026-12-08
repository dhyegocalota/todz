import SwiftUI
import TodzKit

private let dueSymbol = "calendar"

struct DueDateChip: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model
    @State private var isPicking = false

    var body: some View {
        Button { isPicking = true } label: {
            ChipLabel(symbol: dueSymbol, text: text)
                .foregroundStyle(isOverdue ? AnyShapeStyle(Color.red) : AnyShapeStyle(.foreground))
                .chip()
        }
        .buttonStyle(.plain)
        .popover(isPresented: $isPicking) {
            DuePicker(task: task, model: model) { isPicking = false }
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
}
