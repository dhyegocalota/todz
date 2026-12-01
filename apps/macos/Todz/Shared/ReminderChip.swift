import SwiftUI
import TodzKit

private let emptySymbol = "bell"
private let filledSymbol = "bell.fill"
private let nameSeparator = ", "

struct ReminderChip: View {
    let task: BoardTask

    var body: some View {
        Menu {
            ReminderMenuContent(task: task)
        } label: {
            ChipSurface {
                ChipContent(symbol: hasReminders ? filledSymbol : emptySymbol, text: text)
            }
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .disabled(because: task.task.dueDate == nil ? ReminderChipCopy.setDueDateFirst : nil)
        .accessibilityLabel(ReminderChipCopy.reminder)
        .accessibilityValue(text)
    }

    private var hasReminders: Bool {
        !task.task.reminders.isEmpty
    }

    private var text: String {
        guard hasReminders else { return ReminderChipCopy.reminder }
        return task.task.reminders.map(ReminderCopy.name).joined(separator: nameSeparator)
    }
}
