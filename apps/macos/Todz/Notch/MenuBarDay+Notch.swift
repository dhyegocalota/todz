import TodzKit

extension MenuBarDay {
    @MainActor static func today(of workspace: Workspace, appModel: AppModel, windowState: MainWindowState) -> MenuBarDay {
        let state = TaskListState.of(workspace: workspace, item: .today, model: appModel, lingers: windowState.lingers)
        return MenuBarDay(
            open: state.todaySections.prefix(1).flatMap(\.tasks),
            doneToday: state.todaySections.dropFirst().flatMap(\.tasks),
            pendingCount: state.todaySections.flatMap(\.pendingTasks).count,
            isClosingDay: false,
            load: state.menuBarLoad
        )
    }
}
