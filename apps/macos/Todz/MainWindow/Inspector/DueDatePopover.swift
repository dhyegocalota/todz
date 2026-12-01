import SwiftUI
import TodzKit

struct DueDatePopover: View {
    let task: BoardTask
    let pickedDate: Date?
    let pick: (Date) -> Void
    let clear: () -> Void

    var body: some View {
        VStack {
            if let pickedDate {
                DatePicker(InspectorCopy.due, selection: Binding { pickedDate } set: { pick($0) }, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
            }
            DueTimeEditor(task: task)
            Button(InspectorCopy.clearDueDate, action: clear)
                .disabled(task.task.dueDate == nil)
        }
        .padding()
    }
}
