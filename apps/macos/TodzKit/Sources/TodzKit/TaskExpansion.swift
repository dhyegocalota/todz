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

    public mutating func apply(_ event: Event) {
        switch event {
        case .opened(let key):
            openTask = key
            isEditingTitle = true
        case .titleSubmitted:
            isEditingTitle = false
        case .escaped:
            close()
        case .selected(let key):
            guard key != openTask else { return }
            close()
        }
    }

    public func isOpen(_ key: TaskKey) -> Bool {
        openTask == key
    }

    private mutating func close() {
        openTask = nil
        isEditingTitle = false
    }
}
