extension AppModel {
    public var weekAhead: WeekAhead? {
        taskViews.map { WeekAhead(schedule: $0.upcomingSchedule, today: today) }
    }
}
