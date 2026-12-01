public enum DueRule {
    // NB ADR 0143: a timed task is overdue once its minute has passed; an untimed task due today never is.
    public static func isOverdue(dueDate: CalendarDate?, dueTime: WallTime?, today: CalendarDate, wallTime: WallTime) -> Bool {
        guard let dueDate else { return false }
        guard dueDate == today else { return dueDate < today }
        guard let dueTime else { return false }
        return dueTime < wallTime
    }
}
