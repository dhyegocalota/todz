public enum DueTimeChoices {
    public static let defaultTime = WallTime(hour: 9, minute: 0)

    public static let quickTimes = [
        WallTime(hour: 9, minute: 0),
        WallTime(hour: 12, minute: 0),
        WallTime(hour: 15, minute: 0),
        WallTime(hour: 18, minute: 0),
    ]
}
