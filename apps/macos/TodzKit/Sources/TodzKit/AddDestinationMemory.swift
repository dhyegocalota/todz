import Foundation

public struct AddDestinationMemory {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    public func remembered(for surface: AddSurface) -> String? {
        nil
    }

    public func remember(projectIdentifier: String, for surface: AddSurface) {}
}
