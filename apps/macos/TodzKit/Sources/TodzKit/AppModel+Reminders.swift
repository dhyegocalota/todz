extension AppModel {
    // NB ADR 0144: reminders come from the open tasks of the workspaces this Mac may show, never a locked-away one.
    public var reminderTasks: [ReminderTask] {
        let shownBoard = board.applying(outbox)
        return visibleWorkspaces.flatMap(\.projects).flatMap { project in
            shownBoard.tasks(projectIdentifier: project.identifier)
                .filter { $0.state == .open }
                .map { ReminderTask(key: TaskKey(projectIdentifier: project.identifier, number: $0.number), task: $0) }
        }
    }

    public var reminderPlan: ReminderPlan {
        ReminderPlan(tasks: reminderTasks, timeZone: timeZone)
    }
}
