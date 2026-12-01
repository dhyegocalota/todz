import Foundation

private let storageKeyPrefix = "addDestination."

public struct AddDestinationMemory {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public func remembered(for surface: AddSurface) -> String? {
        defaults.string(forKey: storageKey(of: surface))
    }

    public func remember(projectIdentifier: String, for surface: AddSurface) {
        defaults.set(projectIdentifier, forKey: storageKey(of: surface))
    }

    public func forget() {
        AddSurface.allCases.forEach { defaults.removeObject(forKey: storageKey(of: $0)) }
    }

    private func storageKey(of surface: AddSurface) -> String {
        storageKeyPrefix + surface.rawValue
    }
}
