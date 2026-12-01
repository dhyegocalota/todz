import SwiftUI
import TodzKit

private let duplicateSymbol = "plus.square.on.square"

struct TaskActionButtons: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: ComfortMetrics.Spacing.small) {
            CopyButton(title: TaskActionCopy.copy, spokenTitle: TaskActionCopy.copyAsMarkdown) {
                Pasteboard.copy(markdown: TaskMarkdown.of(task))
            }
            .help(TaskActionCopy.copyAsMarkdown)
            Button(TaskActionCopy.duplicate, systemImage: duplicateSymbol) {
                Task { await model.duplicate(task: task.key) }
            }
            .help(TaskActionCopy.duplicate)
        }
        .buttonStyle(TaskActionButtonStyle())
    }
}
