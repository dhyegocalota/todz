import SwiftUI
import TodzKit

private let clearedTitle = ""
private let addSymbol = "plus"

struct AddTaskField<Focus: Hashable>: View {
    let destination: AddTaskDestination
    let selection: AddedTaskSelection
    let focus: FocusState<Focus?>.Binding
    let focusedValue: Focus
    let onEscape: (AddTaskFieldEscape) -> Void
    var onNavigate: ((MenuBarDirection) -> Void)?
    @Environment(AppModel.self) private var model
    @State private var title = clearedTitle
    @State private var localIssue: RuleIssue?
    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(Image(systemName: addSymbol))
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
                TextField(MainWindowCopy.addPlaceholder, text: $title)
                    .textFieldStyle(.plain)
                    .focused(focus, equals: focusedValue)
                    .onSubmit(submit)
                    .accessibilityAction(named: AccessibilityCopy.addTask, submit)
                    .onExitCommand(perform: clear)
                    .onKeyPress(keys: [.upArrow, .downArrow], action: navigate)
                    .onChange(of: destination) {
                        title = clearedTitle
                        localIssue = nil
                    }
                if !isFocused {
                    Text(MenuBarCopy.newTaskKeycap)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
            .font(.title3)
            .padding(.horizontal, FormMetrics.fieldHorizontalPadding)
            .padding(.vertical, FormMetrics.fieldVerticalPadding)
            .frame(minHeight: ComfortMetrics.RowHeight.composer)
            .modifier(GlassSurface(cornerRadius: FormMetrics.panelCornerRadius))
            .overlay { ring }
            .onHover { isHovered = $0 }
            if let shownIssue {
                Text(shownIssue.copy)
                    .foregroundStyle(.red)
            }
        }
        .padding(.horizontal)
        .preference(key: NotchInputHold.self, value: !title.isEmpty)
    }

    private var ring: some View {
        RoundedRectangle(cornerRadius: FormMetrics.panelCornerRadius, style: .continuous)
            .strokeBorder(ringColor, lineWidth: isFocused ? FormMetrics.focusRingWidth : FormMetrics.restRingWidth)
            .todzAnimation(.snap, value: isFocused)
            .todzAnimation(.snap, value: isHovered)
    }

    private var ringColor: Color {
        guard !isFocused else { return Color.accentColor }
        return isHovered ? Color.secondary : Color(nsColor: .separatorColor)
    }

    private var isFocused: Bool {
        focus.wrappedValue == focusedValue
    }

    private var shownIssue: RuleIssue? {
        guard let localIssue else { return model.ruleIssues[destination.target] }
        return localIssue
    }

    private func navigate(_ press: KeyPress) -> KeyPress.Result {
        guard let onNavigate else { return .ignored }
        onNavigate(press.key == .upArrow ? .up : .down)
        return .handled
    }

    private func clear() {
        let escape: AddTaskFieldEscape = title.isEmpty ? .wasEmpty : .clearedTitle
        title = clearedTitle
        localIssue = nil
        onEscape(escape)
    }

    private func submit() {
        switch AddFieldSubmission.of(title: title) {
        case .ignored:
            return
        case let .refused(issue):
            localIssue = issue
        case let .accepted(submitted):
            localIssue = nil
            title = clearedTitle
            Task { await model.addTask(title: submitted, projectIdentifier: destination.projectIdentifier, dueDate: destination.dueDate, selection: selection) }
        }
    }
}
