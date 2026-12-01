import SwiftUI
import TodzKit

struct RecurrencePicker: View {
    let task: BoardTask
    @State private var isEditing = false

    var body: some View {
        Button { isEditing = true } label: { Text(RecurrenceCopy.summary(of: task.task.recurrence)).chip() }
            .buttonStyle(.plain)
            .popover(isPresented: $isEditing) { RecurrenceEditor(task: task) }
    }
}
