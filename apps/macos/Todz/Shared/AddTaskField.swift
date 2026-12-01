import SwiftUI
import TodzKit

private let clearedTitle = ""
private let addSymbol = "plus"

struct AddTaskField<Focus: Hashable>: View {
    let destination: AddTaskDestination
    let surface: AddSurface
    let selection: AddedTaskSelection
    let focus: FocusState<Focus?>.Binding
    let focusedValue: Focus
    let onEscape: (AddTaskFieldEscape) -> Void
    var onNavigate: ((MenuBarDirection) -> Void)?
    @Environment(AppModel.self) private var model
    @State private var title = clearedTitle
    @State private var localIssue: RuleIssue?
    @State private var flow: AddFlow?

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(Image(systemName: addSymbol))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField(MainWindowCopy.addPlaceholder, text: $title)
                    .textFieldStyle(.plain)
                    .focused(focus, equals: focusedValue)
                    .onSubmit(submit)
                    .accessibilityAction(named: AccessibilityCopy.addTask, submit)
                    .onExitCommand(perform: clear)
                    .onKeyPress(keys: [.upArrow, .downArrow], action: navigate)
                    .onKeyPress(keys: [.return], action: breakLine)
                    .onChange(of: title, closeFlow)
                    .onChange(of: model.destinationOptions, closeFlow)
                    .onChange(of: destination) {
                        title = clearedTitle
                        localIssue = nil
                        flow = nil
                    }
                if !isFocused {
                    Text(MenuBarCopy.newTaskKeycap)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, FormMetrics.fieldHorizontalPadding)
            .padding(.vertical, FormMetrics.fieldVerticalPadding)
            .modifier(GlassSurface(cornerRadius: FormMetrics.panelCornerRadius))
            .overlay { ring }
            if let flow {
                AddTaskConfirmStrip(flow: flow, onSelect: { self.flow = flow.selecting($0) }, onConfirm: confirm)
                    .transition(.opacity)
            }
            if let shownIssue {
                Text(shownIssue.copy)
                    .foregroundStyle(.red)
            }
        }
        .todzMotion(.disclosure, value: flow?.titles)
        .padding(.horizontal)
    }

    private var ring: some View {
        RoundedRectangle(cornerRadius: FormMetrics.panelCornerRadius, style: .continuous)
            .strokeBorder(isFocused ? Color.accentColor : Color(nsColor: .separatorColor), lineWidth: isFocused ? FormMetrics.focusRingWidth : FormMetrics.restRingWidth)
            .todzAnimation(.snap, value: isFocused)
    }

    private var isFocused: Bool {
        focus.wrappedValue == focusedValue
    }

    private var shownIssue: RuleIssue? {
        guard let localIssue else { return model.ruleIssues[destination.target] }
        return localIssue
    }

    private func navigate(_ press: KeyPress) -> KeyPress.Result {
        let direction: MenuBarDirection = press.key == .upArrow ? .up : .down
        guard flow?.list == nil else {
            flow = flow?.moving(direction)
            return .handled
        }
        guard let onNavigate else { return .ignored }
        onNavigate(direction)
        return .handled
    }

    private func breakLine(_ press: KeyPress) -> KeyPress.Result {
        let isBreakChord = press.modifiers.contains(.shift) || press.modifiers.contains(.option)
        guard isBreakChord, flow == nil else { return .ignored }
        title += "\n"
        return .handled
    }

    private func clear() {
        guard flow == nil else { return closeFlow() }
        let escape: AddTaskFieldEscape = title.isEmpty ? .wasEmpty : .clearedTitle
        title = clearedTitle
        localIssue = nil
        onEscape(escape)
    }

    private func closeFlow() {
        flow = nil
    }

    private func submit() {
        guard flow == nil else { return confirm() }
        switch AddFieldSubmission.of(text: title) {
        case .ignored:
            return
        case let .refused(issue):
            localIssue = issue
        case let .accepted(titles):
            localIssue = nil
            start(titles)
        }
    }

    private func start(_ titles: [String]) {
        guard AddPreview.isNeeded(titleCount: titles.count, choosesDestination: model.choosesAddDestination) else { return add(titles, to: destination) }
        flow = AddFlow(titles: titles, list: model.choosesAddDestination ? destinationList : nil)
    }

    private var destinationList: DestinationList {
        let preselected = model.addDestination(for: surface, fallback: destination)
        return DestinationList(options: model.destinationOptions, preselected: preselected.projectIdentifier)
    }

    private func confirm() {
        guard let flow else { return }
        guard let option = flow.highlighted else { return add(flow.titles, to: destination) }
        let chosen = AddTaskDestination(projectIdentifier: option.projectIdentifier, dueDate: destination.dueDate)
        model.rememberAddDestination(chosen, for: surface)
        add(flow.titles, to: chosen)
    }

    private func add(_ titles: [String], to target: AddTaskDestination) {
        flow = nil
        title = clearedTitle
        Task { await model.addTasks(titles: titles, projectIdentifier: target.projectIdentifier, dueDate: target.dueDate, selection: selection) }
    }
}
