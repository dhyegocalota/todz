import Foundation

public struct OverdueFlagPreference {
    public static let isOnStorageKey = "flagsOverdueTasks"
    public static let isOnByDefault = true
    public static let announcedStorageKey = "announcedOverdueMoments"

    private let domain: PersistentDomain

    public init(defaults: UserDefaults, domainName: String) {
        domain = PersistentDomain(defaults: defaults, name: domainName)
    }

    public static func registerDefaults(in defaults: UserDefaults) {
        defaults.register(defaults: [isOnStorageKey: isOnByDefault])
    }

    public var isOn: Bool {
        guard let stored = domain.value(forKey: Self.isOnStorageKey) as? Bool else { return Self.isOnByDefault }
        return stored
    }

    public var announced: Set<String> {
        Set(announcedDueDates.keys)
    }

    public func markAnnounced(_ keys: [OverdueKey], today: CalendarDate) {
        let marked = Dictionary(keys.map { ($0.text, $0.dueDate.text) }, uniquingKeysWith: { first, _ in first })
        let yesterday = today.adding(days: -1)
        let kept = announcedDueDates.merging(marked) { first, _ in first }.filter { entry in
            guard let dueDate = CalendarDate(text: entry.value) else { return false }
            return dueDate >= yesterday
        }
        domain.set(kept, forKey: Self.announcedStorageKey)
    }

    private var announcedDueDates: [String: String] {
        guard let stored = domain.value(forKey: Self.announcedStorageKey) as? [String: String] else { return [:] }
        return stored
    }
}
