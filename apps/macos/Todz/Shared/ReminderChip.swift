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
            ChipLabel(symbol: hasReminders ? filledSymbol : emptySymbol, text: text).chip()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .chipAvailability(task.task.dueDate == nil ? ReminderChipCopy.setDueDateFirst : nil)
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
