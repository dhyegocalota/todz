import SwiftUI
import TodzKit

struct TitleField<Field: Hashable>: View {
    let task: BoardTask
    let focus: FocusState<Field?>.Binding
    let field: Field
    let restingField: Field
    let font: Font
    let movesCaretToEndOnFocus: Bool
    let onSubmitted: () -> Void
    let onEscaped: () -> Void
    @Environment(AppModel.self) private var model
    @State private var draft: String
    @State private var localIssue: RuleIssue?

    init(
        task: BoardTask,
        focus: FocusState<Field?>.Binding,
        field: Field,
        restingField: Field,
        font: Font = .title2,
        movesCaretToEndOnFocus: Bool = false,
        onSubmitted: @escaping () -> Void = {},
        onEscaped: @escaping () -> Void = {}
    ) {
        self.task = task
        self.focus = focus
        self.field = field
        self.restingField = restingField
        self.font = font
        self.movesCaretToEndOnFocus = movesCaretToEndOnFocus
        self.onSubmitted = onSubmitted
        self.onEscaped = onEscaped
        _draft = State(initialValue: task.task.title)
    }

    var body: some View {
        VStack(alignment: .leading) {
            TextField(task.task.title, text: $draft, axis: .vertical)
                .textFieldStyle(.plain)
                .font(font)
                .fontWeight(.semibold)
                .focused(focus, equals: field)
                .onSubmit(submit)
                .onExitCommand(perform: restore)
            if let shownIssue {
                Text(shownIssue.copy)
                    .foregroundStyle(.red)
            }
        }
        .onChange(of: focus.wrappedValue) { previous, current in
            let isLeavingTheField = previous == field && current != field
            guard isLeavingTheField else { return }
            commit()
        }
        .onChange(of: focus.wrappedValue) { _, current in
            let isArrivingAtTheEnd = current == field && movesCaretToEndOnFocus
            guard isArrivingAtTheEnd else { return }
            Task { FieldCaret.moveToEnd() }
        }
        .onChange(of: task.task.title) { previous, saved in
            let isOwnerTyping = focus.wrappedValue == field && draft != previous
            guard !isOwnerTyping else { return }
            draft = saved
        }
        .onDisappear(perform: commit)
    }

    private var shownIssue: RuleIssue? {
        guard let localIssue else { return model.ruleIssue(task: task.key, field: .title) }
        return localIssue
    }

    private func submit() {
        commit()
        guard localIssue == nil else { return }
        onSubmitted()
    }

    private func restore() {
        draft = task.task.title
        localIssue = nil
        focus.wrappedValue = restingField
        onEscaped()
    }

    private func commit() {
        guard draft != task.task.title else { return }
        localIssue = TextCheck.issue(ofTitle: draft)
        guard localIssue == nil else { return }
        Task { await model.updateTitle(task: task.key, title: draft) }
    }
}
