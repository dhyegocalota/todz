import SwiftUI
import TodzKit

private let cardCornerRadius: CGFloat = 12
private let cardPadding: CGFloat = 16
private let sectionSpacing: CGFloat = 16
private let cardShadowOpacity: Double = 0.08
private let cardShadowRadius: CGFloat = 12
private let cardShadowOffset: CGFloat = 4
private let strokeWidth: CGFloat = 1

struct ExpandedTaskRow: View {
    let task: BoardTask
    let item: SidebarItem
    let focus: FocusState<MainWindowFocus?>.Binding
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        VStack(alignment: .leading, spacing: sectionSpacing) {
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
                    .font(.callout)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            TaskProperties(task: task)
            Divider()
            NotesEditor(task: task, unsavedNotes: model.unsavedNotes[task.key])
            Divider()
            TaskActionButtons(task: task)
        }
        .padding(cardPadding)
        .background(.background, in: card)
        .overlay { card.strokeBorder(Color(nsColor: .separatorColor), lineWidth: strokeWidth) }
        .shadow(color: .black.opacity(cardShadowOpacity), radius: cardShadowRadius, y: cardShadowOffset)
        .padding(.vertical, cardShadowOffset)
        .selectionDisabled()
    }

    private var card: RoundedRectangle {
        RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
    }

    private func endTitleEditing() {
        windowState.expansion.apply(.titleSubmitted)
    }

    private func collapse() {
        windowState.expansion.apply(.escaped)
    }
}
