extension AppModel {
    public var overdueBoard: OverdueBoard? {
        guard isTodayKnown(in: shownWorkspaces), let taskViews else { return nil }
        return OverdueBoard(open: taskViews.today.open, today: today, wallTime: wallTime, timeZone: timeZone)
    }
}
