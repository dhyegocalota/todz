public struct WeekAheadDay: Equatable, Sendable {
    public let day: CalendarDate
    public let tasks: [BoardTask]
}

public struct WeekAhead: Equatable, Sendable {
    // NB ADR 0145: the week ahead is tomorrow through the seventh day, shown at most eight rows deep.
    public static let windowDays = 7
    public static let rowLimit = 8

    public let totalCount: Int
    public let shownDays: [WeekAheadDay]

    public init(schedule: [UpcomingDay], today: CalendarDate) {
        let lastDay = today.adding(days: Self.windowDays)
        let days = schedule
            .filter { $0.day > today && $0.day <= lastDay }
            .map { WeekAheadDay(day: $0.day, tasks: $0.tasks) }
        totalCount = days.reduce(0) { $0 + $1.tasks.count }
        shownDays = days.reduce(into: (days: [WeekAheadDay](), remaining: Self.rowLimit)) { shown, day in
            let tasks = day.tasks.prefix(shown.remaining)
            guard !tasks.isEmpty else { return }
            shown.days.append(WeekAheadDay(day: day.day, tasks: Array(tasks)))
            shown.remaining -= tasks.count
        }.days
    }

    public var isEmpty: Bool {
        totalCount == 0
    }

    public var shownKeys: [TaskKey] {
        shownDays.flatMap(\.tasks).map { TaskKey(projectIdentifier: $0.project.identifier, number: $0.task.number) }
    }

    public var hiddenCount: Int {
        totalCount - shownKeys.count
    }
}
