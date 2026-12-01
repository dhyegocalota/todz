import Foundation

public enum WeekAheadPreference {
    public static let storageKey = "expandsWeekAhead"
    public static let isExpandedByDefault = false

    public static func registerDefault(in defaults: UserDefaults) {
        defaults.register(defaults: [storageKey: isExpandedByDefault])
    }
}
