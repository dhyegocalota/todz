import SwiftUI
import TodzKit

private let repeatSymbol = "repeat"

struct RecurrencePicker: View {
    let task: BoardTask
    @State private var isEditing = false

    var body: some View {
        Button { isEditing = true } label: { ChipLabel(symbol: repeatSymbol, text: RecurrenceCopy.summary(of: task.task.recurrence)).chip() }
            .buttonStyle(.plain)
            .popover(isPresented: $isEditing) { RecurrenceEditor(task: task) }
    }
}
