public struct DestinationList: Equatable, Sendable {
    public let options: [DestinationOption]
    public private(set) var query = ""
    public private(set) var highlightedIdentifier: String?

    public init(options: [DestinationOption], preselected projectIdentifier: String) {
        self.options = options
    }

    public var shown: [DestinationOption] {
        []
    }

    public var highlighted: DestinationOption? {
        nil
    }

    public mutating func filter(by query: String) {}

    public mutating func moveHighlight(_ direction: MenuBarDirection) {}
}
