import SwiftUI
import TodzKit

private let cardCornerRadius: CGFloat = 12
private let cardPadding: CGFloat = 12
private let sectionSpacing: CGFloat = 8
private let excerptLineLimit = 4
private let openSymbol = "arrow.up.forward.app"

struct MenuBarExpandedRow: View {
    let task: BoardTask
    let focus: FocusState<MenuBarFocus?>.Binding
    let reveal: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        VStack(alignment: .leading, spacing: sectionSpacing) {
            HStack(alignment: .firstTextBaseline) {
                TaskCheckbox(task: task, item: .today)
                    .font(.title3)
                TitleField(
                    task: task,
                    focus: focus,
                    field: .openTitle(task.key),
                    restingField: .row(task.key),
                    font: .title3,
                    movesCaretToEndOnFocus: windowState.menuBarExpansion.isEditingTitle,
                    onSubmitted: endTitleEditing,
                    onEscaped: collapse
                )
            }
            if meta.hasSubline {
                MenuBarRowMetaLine(meta: meta)
            }
            if let excerpt {
                Text(excerpt)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(excerptLineLimit)
                    .truncationMode(.tail)
            }
            HStack {
                TaskActionButtons(task: task)
                Spacer()
                Button(TaskActionCopy.openInTodz, systemImage: openSymbol, action: reveal)
                    .buttonStyle(TaskActionButtonStyle())
                    .help(TaskActionCopy.openInTodz)
            }
        }
        .padding(cardPadding)
        .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous))
        .padding(.horizontal)
        .onChange(of: focus.wrappedValue) { _, current in
            guard let current else { return }
            windowState.menuBarExpansion.apply(.selected(current.focusedTask))
        }
        .task { focus.wrappedValue = .openTitle(task.key) }
    }

    private var meta: MenuBarRowMeta {
        MenuBarRowMeta(task: task, today: model.today, shownWorkspaceCount: model.shownWorkspaces.count)
    }

    private var excerpt: String? {
        NoteExcerpt.of(markdown: task.task.notes)?.text(diagramWord: NotesCopy.diagram)
    }

    private func endTitleEditing() {
        windowState.menuBarExpansion.apply(.titleSubmitted)
    }

    private func collapse() {
        windowState.menuBarExpansion.apply(.escaped)
    }
}
