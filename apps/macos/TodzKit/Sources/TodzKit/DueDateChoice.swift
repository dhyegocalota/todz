public enum DueDateChoice: CaseIterable, Sendable {
    case today
    case tomorrow
    case nextWeek

    public func dueDate(today: CalendarDate) -> CalendarDate {
        fatalError("dueDate is not implemented")
    }
}
