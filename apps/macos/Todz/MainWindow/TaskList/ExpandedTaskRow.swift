import SwiftUI
import TodzKit

private let strokeWidth: CGFloat = 1

struct ExpandedTaskRow: View {
    let task: BoardTask
    let item: SidebarItem
    let focus: FocusState<MainWindowFocus?>.Binding
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.large) {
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
            TaskChipRow(task: task)
            Text(TaskProvenance.addedLine(of: task, timeZone: model.timeZone))
                .font(.callout)
                .foregroundStyle(.secondary)
            Divider()
            NotesEditor(task: task, unsavedNotes: model.unsavedNotes[task.key])
            Divider()
            TaskActionButtons(task: task)
        }
        .padding(ComfortMetrics.Spacing.large)
        .background(.background, in: card)
        .overlay { card.strokeBorder(Color(nsColor: .separatorColor), lineWidth: strokeWidth) }
        .shadow(color: .black.opacity(ComfortMetrics.CardShadow.opacity), radius: ComfortMetrics.CardShadow.radius, y: ComfortMetrics.CardShadow.offset)
        .padding(.vertical, ComfortMetrics.CardShadow.offset)
        .selectionDisabled()
    }

    private var card: RoundedRectangle {
        RoundedRectangle(cornerRadius: ComfortMetrics.Radius.card, style: .continuous)
    }

    private func endTitleEditing() {
        windowState.expansion.apply(.titleSubmitted)
    }

    private func collapse() {
        windowState.expansion.apply(.escaped)
    }
}
