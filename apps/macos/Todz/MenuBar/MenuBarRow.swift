import SwiftUI
import TodzKit

private let dayCloseOutcomes: [String: LingerOutcome] = ["d": .done, "t": .dueTomorrow, "n": .noDueDate]
private let duplicateKey: KeyEquivalent = "d"
private let openWindowKey: KeyEquivalent = "o"

struct MenuBarRow: View {
    let task: BoardTask
    let isUpNext: Bool
    var item: SidebarItem = .today
    let focus: FocusState<MenuBarFocus?>.Binding
    let navigate: (MenuBarDirection) -> Void
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState
    @Environment(MenuBarPanel.self) private var panel
    @Environment(DayCloseCoordinator.self) private var dayClose
    @State private var isHovered = false

    var body: some View {
        Group {
            if isOpen {
                MenuBarExpandedRow(task: task, focus: focus, reveal: reveal)
            }
            if !isOpen {
                collapsed
            }
        }
        .todzMotion(.expand, value: isOpen)
    }

    private var collapsed: some View {
        padded
            .background(isUpNext ? AnyShapeStyle(.fill.quaternary) : AnyShapeStyle(Color.clear), in: shape)
            .rowHighlight(isHovered: isHovered, isFocused: isFocused)
            .padding(.horizontal)
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .onTapGesture(count: 2, perform: reveal)
            .simultaneousGesture(TapGesture().onEnded(focusRow))
            .focusable()
            .focused(focus, equals: .row(task.key))
            .focusEffectDisabled()
            .onKeyPress(.return) {
                guard dayClose.acceptsKeyActions else { return .ignored }
                open()
                return .handled
            }
            .onKeyPress(.space) {
                guard dayClose.acceptsKeyActions else { return .ignored }
                complete()
                return .handled
            }
            .onKeyPress(keys: [.upArrow, .downArrow]) { press in
                navigate(press.key == .upArrow ? .up : .down)
                return .handled
            }
            .onKeyPress(keys: [.delete]) { press in
                guard press.modifiers == .command else { return .ignored }
                Task { TaskDeletionPrompt.confirm(task, model: model) }
                return .handled
            }
            .onKeyPress(keys: [openWindowKey]) { press in
                guard press.modifiers == .command else { return .ignored }
                reveal()
                return .handled
            }
            .onKeyPress(keys: [duplicateKey]) { press in
                guard press.modifiers == .command else { return .ignored }
                duplicate()
                return .handled
            }
            .onCopyCommand { [Pasteboard.itemProvider(markdown: TaskMarkdown.of(task))] }
            .onKeyPress(characters: CharacterSet(charactersIn: dayCloseOutcomes.keys.joined())) { press in
                let isActionable = isActing && press.modifiers.isEmpty && dayClose.acceptsKeyActions
                guard isActionable, let outcome = dayCloseOutcomes[press.characters] else { return .ignored }
                act(outcome)
                return .handled
            }
            .contextMenu {
                Button(TaskActionCopy.copyAsMarkdown) { Pasteboard.copy(markdown: TaskMarkdown.of(task)) }
                Button(TaskActionCopy.duplicate, action: duplicate)
                Button(TaskActionCopy.openInTodz, action: reveal)
                TaskScheduleMenus(task: task, model: model, pickCustomDue: pickCustomDue)
                Divider()
                Button(MainWindowCopy.deleteTask) { TaskDeletionPrompt.confirm(task, model: model) }
            }
    }

    @ViewBuilder private var padded: some View {
        if isUpNext {
            stack
                .padding(ComfortMetrics.Spacing.medium)
                .frame(minHeight: ComfortMetrics.RowHeight.popoverCard)
        }
        if !isUpNext {
            stack
                .padding(.horizontal, ComfortMetrics.Spacing.medium)
                .padding(.vertical, ComfortMetrics.Spacing.small)
                .frame(minHeight: ComfortMetrics.RowHeight.popoverRow)
        }
    }

    private var stack: some View {
        VStack(alignment: .leading) {
            line
            if dayClose.isClosingDay {
                MenuBarDayCloseActions(task: task, onAct: act)
            }
        }
    }

    private var line: some View {
        HStack(alignment: .firstTextBaseline) {
            TaskCheckbox(task: task, item: item, hitTarget: isUpNext ? ComfortMetrics.HitTarget.window : ComfortMetrics.HitTarget.popover, symbolFont: isUpNext ? .title2 : .title3)
            VStack(alignment: .leading) {
                TaskRowTitle(title: task.task.title, isDone: task.isDone)
                    .font(isUpNext ? .title2.weight(.semibold) : .title3)
                if let excerpt {
                    Text(excerpt)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                if meta.hasSubline {
                    MenuBarRowMetaLine(meta: meta)
                }
            }
            Spacer()
            Text(TaskRowCopy.shortId(number: task.task.number))
                .font(.callout)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .opacity(isHovered || isFocused ? 1 : 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(task.task.title)
        .accessibilityValue(meta.spokenValue(state: spokenState))
        .accessibilityAction(.default, open)
        .accessibilityActions {
            Button(task.isDone ? MainWindowCopy.markNotDone : MainWindowCopy.markDone, action: toggleDone)
            Button(TaskActionCopy.openInTodz, action: reveal)
            if isActing {
                Button(AccessibilityCopy.tomorrowLabel(title: task.task.title)) { act(.dueTomorrow) }
                Button(AccessibilityCopy.noDateLabel(title: task.task.title)) { act(.noDueDate) }
            }
        }
    }

    private var meta: MenuBarRowMeta {
        MenuBarRowMeta(task: task, today: model.today, wallTime: model.wallTime, shownWorkspaceCount: model.shownWorkspaces.count)
    }

    private var spokenState: String {
        guard !task.isDone else { return AccessibilityCopy.rowValueDone }
        return isUpNext ? MenuBarCopy.upNext : AccessibilityCopy.rowValueOpen
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: ComfortMetrics.Radius.card, style: .continuous)
    }

    private var isFocused: Bool {
        focus.wrappedValue == .row(task.key)
    }

    private var isOpen: Bool {
        windowState.menuBarExpansion.isOpen(task.key)
    }

    private var excerpt: String? {
        guard !task.isDone else { return nil }
        return NoteExcerpt.of(markdown: task.task.notes)?.text(diagramWord: NotesCopy.diagram)
    }

    private var isActing: Bool {
        let isLingering = windowState.lingers.outcome(of: task.key) != nil
        return dayClose.isClosingDay && !task.isDone && !isLingering
    }

    private func complete() {
        guard dayClose.isClosingDay else {
            toggleDone()
            return
        }
        guard isActing else { return }
        act(.done)
    }

    private func toggleDone() {
        windowState.toggleDone(task: task.key, item: item, model: model)
    }

    private func act(_ outcome: LingerOutcome) {
        windowState.closeDay(task: task.key, outcome: outcome, model: model)
        AccessibilityNotification.Announcement(AccessibilityCopy.announcement(of: outcome)).post()
    }

    private func focusRow() {
        focus.wrappedValue = .row(task.key)
    }

    private func open() {
        windowState.menuBarExpansion.apply(.opened(task.key))
    }

    private func duplicate() {
        Task { await model.duplicate(task: task.key) }
    }

    private func reveal() {
        model.reveal(task: task.key, in: item)
        windowState.isInspectorPresented = true
        panel.close()
        windowState.isMainWindowRequested = true
    }

    private func pickCustomDue() {
        reveal()
        windowState.duePickerTask = task.key
    }
}
