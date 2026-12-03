public enum NotchAnnouncement: Equatable, Sendable {
    case reminder(ReminderAnnouncement)
    case overdue(OverdueMoment)
}
