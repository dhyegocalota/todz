extension AppModel {
    public var reminderTasks: [ReminderTask] {
        []
    }

    public var reminderPlan: ReminderPlan {
        ReminderPlan(tasks: reminderTasks, timeZone: timeZone)
    }
}
