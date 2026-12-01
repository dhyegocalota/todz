import SwiftUI
import TodzKit

private let projectSymbol = "tray"

struct TaskChipRow: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: ComfortMetrics.Spacing.small) {
                projectChip
                dateChips
            }
            VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.small) {
                HStack(spacing: ComfortMetrics.Spacing.small) {
                    projectChip
                    DueDateChip(task: task)
                }
                HStack(spacing: ComfortMetrics.Spacing.small) {
                    RecurrencePicker(task: task)
                    ReminderChip(task: task)
                }
            }
        }
    }

    private var projectChip: some View {
        TaskMoveMenu(key: task.key, model: model) {
            ChipLabel(symbol: projectSymbol, text: task.project.name).chip()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
    }

    @ViewBuilder private var dateChips: some View {
        DueDateChip(task: task)
        RecurrencePicker(task: task)
        ReminderChip(task: task)
    }
}
