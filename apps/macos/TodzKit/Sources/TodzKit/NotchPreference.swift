import Foundation

public struct NotchPreference {
    public static let isOnStorageKey = "showsNotchPopover"
    public static let isOnByDefault = false
    public static let showsEarsStorageKey = "showsNotchGlance"
    public static let showsEarsByDefault = false

    private let domain: PersistentDomain

    public init(defaults: UserDefaults, domainName: String) {
        domain = PersistentDomain(defaults: defaults, name: domainName)
    }

    public static func registerDefaults(in defaults: UserDefaults) {
        defaults.register(defaults: [isOnStorageKey: isOnByDefault])
    }

    public var isOn: Bool {
        domain.value(forKey: Self.isOnStorageKey) as? Bool == true
    }

    public var showsEars: Bool {
        false
    }
}
