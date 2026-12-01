import SwiftUI
import TodzKit

struct RecurrencePicker: View {
    let task: BoardTask
    @State private var isEditing = false

    var body: some View {
        Button(RecurrenceCopy.summary(of: task.task.recurrence)) { isEditing = true }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .popover(isPresented: $isEditing) { RecurrenceEditor(task: task) }
    }
}
