import SwiftUI
import TodzKit

private struct ShownSignature: Equatable {
    let count: Int
    let lastKey: TaskKey?
}

struct TaskRows: View {
    let sections: [TaskSection]
    let item: SidebarItem
    let arriving: Set<RowIdentity>
    let focus: FocusState<MainWindowFocus?>.Binding
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState
    @State private var knownRows: ShownRows?

    var body: some View {
        @Bindable var model = model
        let cascade = cascadeIndices
        ScrollViewReader { proxy in
            List(selection: $model.selectedTask) {
                ForEach(sections) { section in
                    Section {
                        ForEach(section.tasks, id: \.key) { task in
                            TaskRow(task: task, item: item)
                                .draggable(TaskTransfer.text(of: task.key))
                                .todzEntrance(isEntering: arriving.contains(task.rowIdentity))
                                .todzCascade(index: cascade[task.rowIdentity])
                                .listRowSeparator(.hidden)
                                .listRowInsets(rowInsets)
                                .tag(task.key)
                        }
                        .onMove(perform: section.hasManualOrder ? { move(section: section, source: $0, offset: $1) } : nil)
                        ForEach(section.pendingTasks, id: \.idempotencyKey) { pendingTask in
                            PendingTaskRow(task: pendingTask, item: item)
                                .todzEntrance(isEntering: arriving.contains(pendingTask.rowIdentity))
                                .todzCascade(index: cascade[pendingTask.rowIdentity])
                                .listRowSeparator(.hidden)
                                .listRowInsets(rowInsets)
                                .selectionDisabled()
                        }
                    } header: {
                        TaskSectionHeader(section: section)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .todzMotion(.reorder, value: shownSignature)
            .todzMotion(.listRemove, value: shownSignature.count)
            .onChange(of: shownRows, initial: true) { _, shown in
                knownRows = shown
            }
            .focused(focus, equals: .list)
            .task {
                guard windowState.openingFocus == .list else { return }
                focus.wrappedValue = .list
            }
            .onKeyPress(.space) {
                toggleSelectedTask()
                return .handled
            }
            .onKeyPress(keys: [.delete, .deleteForward]) { press in
                deleteOnChord(press)
                return .handled
            }
            .contextMenu(forSelectionType: TaskKey.self) { keys in
                if let key = keys.first {
                    TaskRepeatMenu(key: key, model: model)
                    TaskMoveMenu(key: key, model: model) { Text(AddFlowCopy.moveTo) }
                    Button(MainWindowCopy.deleteTask) { windowState.requestDeletion(task: key, model: model) }
                }
            } primaryAction: { keys in
                guard !keys.isEmpty else { return }
                windowState.openInspectorTitle()
            }
            .onAppear { PerfProbe.shared?.rowsAppeared() }
            .task { await ScrollWalk.run(sections: sections, proxy: proxy) }
            .onChange(of: model.selectedTask) { _, selectedTask in
                guard let selectedTask else { return }
                Task { proxy.scrollTo(selectedTask) }
            }
        }
    }

    private var rowInsets: EdgeInsets {
        EdgeInsets(
            top: ComfortMetrics.Spacing.extraSmall,
            leading: ComfortMetrics.Spacing.small,
            bottom: ComfortMetrics.Spacing.extraSmall,
            trailing: ComfortMetrics.Spacing.small
        )
    }

    private var orderedIdentities: [RowIdentity] {
        sections.flatMap { $0.tasks.map(\.rowIdentity) + $0.pendingTasks.map(\.rowIdentity) }
    }

    private var shownRows: ShownRows {
        ShownRows(item: item, identities: Set(orderedIdentities))
    }

    private var cascadeIndices: [RowIdentity: Int] {
        RowArrival.indices(known: knownRows, current: shownRows, ordered: orderedIdentities)
    }

    private var shownSignature: ShownSignature {
        ShownSignature(count: sections.reduce(0) { $0 + $1.tasks.count }, lastKey: sections.last?.tasks.last?.key)
    }

    private func toggleSelectedTask() {
        guard let selectedTask = model.selectedTask else { return }
        windowState.toggleDone(task: selectedTask, item: item, model: model)
    }

    private func deleteOnChord(_ press: KeyPress) {
        let isDeleteChord = press.key == .delete && press.modifiers == .command
        guard isDeleteChord, let selectedTask = model.selectedTask else { return }
        Task { windowState.requestDeletion(task: selectedTask, model: model) }
    }

    private func move(section: TaskSection, source: IndexSet, offset: Int) {
        guard let index = source.first else { return }
        guard let placement = CompletionLingers.placement(moving: index, toOffset: offset, in: section.tasks) else { return }
        let moving = section.tasks[index]
        Task { await model.move(task: moving.key, placement: placement) }
    }
}
