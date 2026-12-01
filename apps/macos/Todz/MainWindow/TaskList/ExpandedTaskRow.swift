import SwiftUI
import TodzKit

struct ExpandedTaskRow: View {
    let task: BoardTask
    let item: SidebarItem
    let focus: FocusState<MainWindowFocus?>.Binding
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                TaskCheckbox(task: task, item: item)
                TitleField(
                    task: task,
                    focus: focus,
                    field: .expandedTitle,
                    restingField: .list,
                    movesCaretToEndOnFocus: windowState.expansion.isEditingTitle,
                    onSubmitted: endTitleEditing,
                    onEscaped: collapse
                )
                Text(TaskRowCopy.shortId(number: task.task.number))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            TaskProperties(task: task)
            NotesEditor(task: task, unsavedNotes: model.unsavedNotes[task.key])
            TaskActionButtons(task: task)
        }
        .padding(.vertical)
    }

    private func endTitleEditing() {
        windowState.expansion.apply(.titleSubmitted)
        focus.wrappedValue = .list
    }

    private func collapse() {
        windowState.expansion.apply(.escaped)
    }
}
