import Foundation

public struct OverdueFlagPreference {
    public static let isOnStorageKey = "flagsOverdueTasks"
    public static let isOnByDefault = true
    public static let announcedStorageKey = "announcedOverdueMoments"

    private let domain: PersistentDomain

    public init(defaults: UserDefaults, domainName: String) {
        domain = PersistentDomain(defaults: defaults, name: domainName)
    }

    public static func registerDefaults(in defaults: UserDefaults) {}

    public var isOn: Bool {
        false
    }

    public var announced: Set<String> {
        []
    }

    public func markAnnounced(_ keys: [OverdueKey], today: CalendarDate) {}
}
