import SwiftUI
import TodzKit

struct TaskMenuItems: View {
    let model: AppModel
    let windowState: MainWindowState

    var body: some View {
        Button(markTitle) {
            guard let selectedTask = model.selectedTask else { return }
            windowState.toggleDone(task: selectedTask, item: model.selectedItem, model: model)
        }
        .keyboardShortcut(.return, modifiers: .command)
        .disabled(!isTaskSelected)
        Button(MainWindowCopy.moveUp) { move(.up) }
            .keyboardShortcut(.upArrow, modifiers: [.command, .option])
            .disabled(!canMove(.up))
        Button(MainWindowCopy.moveDown) { move(.down) }
            .keyboardShortcut(.downArrow, modifiers: [.command, .option])
            .disabled(!canMove(.down))
        Divider()
        Button(TaskActionCopy.copyAsMarkdown) {
            guard let selectedBoardTask = model.selectedBoardTask else { return }
            Pasteboard.copy(markdown: TaskMarkdown.of(selectedBoardTask))
        }
        .disabled(!isTaskSelected)
        Button(TaskActionCopy.duplicate) {
            guard let selectedTask = model.selectedTask else { return }
            Task { await model.duplicate(task: selectedTask) }
        }
        .disabled(!isTaskSelected)
        if let selectedTask = model.selectedTask {
            TaskRepeatMenu(key: selectedTask, model: model)
            TaskMoveMenu(key: selectedTask, model: model) { Text(AddFlowCopy.moveTo) }
        }
        Divider()
        if let selectedBoardTask = model.selectedBoardTask {
            TaskScheduleMenus(task: selectedBoardTask, model: model) { windowState.duePickerTask = selectedBoardTask.key }
            Divider()
        }
        Button(MainWindowCopy.deleteTask) {
            guard let selectedTask = model.selectedTask else { return }
            windowState.requestDeletion(task: selectedTask, model: model)
        }
        .disabled(!isTaskSelected)
    }

    private var markTitle: String {
        guard let selectedBoardTask = model.selectedBoardTask else { return MainWindowCopy.markDone }
        guard selectedBoardTask.isDone else { return MainWindowCopy.markDone }
        return MainWindowCopy.markNotDone
    }

    private var isTaskSelected: Bool {
        guard model.isReady, let selectedTask = model.selectedTask else { return false }
        return model.boardTask(selectedTask) != nil
    }

    private func canMove(_ direction: TaskMoveDirection) -> Bool {
        guard model.isReady, let selectedTask = model.selectedTask else { return false }
        return model.placement(task: selectedTask, direction: direction) != nil
    }

    private func move(_ direction: TaskMoveDirection) {
        guard let selectedTask = model.selectedTask else { return }
        Task { await model.move(task: selectedTask, direction: direction) }
    }
}
