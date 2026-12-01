import SwiftUI
import TodzKit

private let duplicateSymbol = "plus.square.on.square"

struct TaskActionButtons: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack {
            CopyButton(text: TaskMarkdown.of(task), title: TaskActionCopy.copyAsMarkdown, spokenTitle: TaskActionCopy.copyAsMarkdown)
            Button(TaskActionCopy.duplicate, systemImage: duplicateSymbol) {
                Task { await model.duplicate(task: task.key) }
            }
        }
    }
}
