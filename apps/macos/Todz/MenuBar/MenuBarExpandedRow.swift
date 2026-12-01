import SwiftUI
import TodzKit

struct MenuBarExpandedRow: View {
    let task: BoardTask
    let focus: FocusState<MenuBarFocus?>.Binding
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                TaskCheckbox(task: task, item: .today)
                TitleField(
                    task: task,
                    focus: focus,
                    field: .openTitle(task.key),
                    restingField: .row(task.key),
                    movesCaretToEndOnFocus: windowState.menuBarExpansion.isEditingTitle,
                    onSubmitted: endTitleEditing,
                    onEscaped: collapse
                )
            }
            TaskProperties(task: task)
            NotesEditor(task: task, unsavedNotes: model.unsavedNotes[task.key])
            TaskActionButtons(task: task)
        }
        .padding()
        .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: FormMetrics.fieldCornerRadius, style: .continuous))
        .padding(.horizontal)
        .onChange(of: focus.wrappedValue) { _, current in
            guard let current else { return }
            windowState.menuBarExpansion.apply(.selected(current.focusedTask))
        }
        .task { focus.wrappedValue = .openTitle(task.key) }
    }

    private func endTitleEditing() {
        windowState.menuBarExpansion.apply(.titleSubmitted)
    }

    private func collapse() {
        windowState.menuBarExpansion.apply(.escaped)
    }
}
