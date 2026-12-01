extension AppModel {
    public var wallTime: WallTime {
        WallTime.now(in: timeZone, at: now())
    }
}
