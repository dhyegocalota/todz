public struct TaskExpansion: Equatable, Sendable {
    public enum Event: Equatable, Sendable {
        case opened(TaskKey)
        case titleSubmitted
        case escaped
        case selected(TaskKey?)
    }

    public private(set) var openTask: TaskKey?
    public private(set) var isEditingTitle: Bool

    public init() {
        openTask = nil
        isEditingTitle = false
    }

    public mutating func apply(_ event: Event) {}

    public func isOpen(_ key: TaskKey) -> Bool {
        openTask == key
    }
}
