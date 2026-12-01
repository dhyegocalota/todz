import SwiftUI
import TodzKit

private let noNotes = ""
private let editorMinimumHeight: CGFloat = 120
private let editSymbol = "pencil"
private let previewDelay: Duration = .milliseconds(300)

struct NotesEditor: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model
    @State private var draft: String
    @State private var previewedDraft: String?
    @State private var isEditing: Bool
    @FocusState private var isFocused: Bool

    init(task: BoardTask, unsavedNotes: String?) {
        self.task = task
        let initialDraft = Self.initialDraft(unsavedNotes: unsavedNotes, savedNotes: task.task.notes)
        _draft = State(initialValue: initialDraft)
        _previewedDraft = State(initialValue: Self.previewable(initialDraft))
        _isEditing = State(initialValue: unsavedNotes != nil)
    }

    var body: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                if isEditing {
                    editing
                }
                if !isEditing {
                    reading
                }
            }
            .padding()
            .background(.fill.quaternary)
            if let issue = model.ruleIssue(task: task.key, field: .notes) {
                Text(issue.copy)
                    .foregroundStyle(.red)
            }
        }
        .onChange(of: isFocused) { _, isNowFocused in
            guard !isNowFocused else { return }
            commit()
        }
        .onChange(of: task.task.notes) { previous, saved in
            let isOwnerTyping = isEditing && draft != Self.editableText(previous)
            guard !isOwnerTyping else { return }
            draft = Self.editableText(saved)
        }
        .task(id: draft) { await settlePreview() }
        .onDisappear(perform: commit)
    }

    @ViewBuilder private var editing: some View {
        TextEditor(text: $draft)
            .scrollContentBackground(.hidden)
            .frame(minHeight: editorMinimumHeight)
            .focused($isFocused)
            .onAppear { isFocused = true }
            .onExitCommand(perform: restore)
        if let previewedDraft {
            Divider()
            InspectorSectionTitle(title: NotesCopy.preview)
            NoteView(markdown: previewedDraft)
        }
    }

    @ViewBuilder private var reading: some View {
        if let notes = task.task.notes {
            NoteView(markdown: notes)
            Button(NotesCopy.edit, systemImage: editSymbol, action: beginEditing)
                .buttonStyle(TaskActionButtonStyle())
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        if task.task.notes == nil {
            Button(action: beginEditing) {
                Text(InspectorCopy.notesPlaceholder)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }

    private static func initialDraft(unsavedNotes: String?, savedNotes: String?) -> String {
        guard let unsavedNotes else { return editableText(savedNotes) }
        return unsavedNotes
    }

    private static func editableText(_ notes: String?) -> String {
        guard let notes else { return noNotes }
        return notes
    }

    private static func previewable(_ text: String) -> String? {
        guard !text.allSatisfy(\.isWhitespace) else { return nil }
        return text
    }

    private func settlePreview() async {
        do {
            try await Task.sleep(for: previewDelay)
        } catch {
            return
        }
        previewedDraft = Self.previewable(draft)
    }

    private func beginEditing() {
        draft = Self.editableText(task.task.notes)
        previewedDraft = Self.previewable(draft)
        isEditing = true
    }

    private func restore() {
        model.discardUnsavedNotes(task: task.key)
        draft = Self.editableText(task.task.notes)
        isEditing = false
    }

    private func commit() {
        guard isEditing else { return }
        Task {
            await model.commitNotes(task: task.key, draft: draft)
            guard model.ruleIssue(task: task.key, field: .notes) == nil else { return }
            isEditing = false
        }
    }
}
