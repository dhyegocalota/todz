public struct DestinationList: Equatable, Sendable {
    public let options: [DestinationOption]
    public private(set) var query = ""
    public private(set) var highlightedIdentifier: String?

    public init(options: [DestinationOption], preselected projectIdentifier: String) {
        self.options = options
        let isPreselectedListed = options.contains { $0.projectIdentifier == projectIdentifier }
        highlightedIdentifier = isPreselectedListed ? projectIdentifier : options.first?.projectIdentifier
    }

    public var shown: [DestinationOption] {
        options.filter { $0.matches(query: query) }
    }

    public var highlighted: DestinationOption? {
        shown.first { $0.projectIdentifier == highlightedIdentifier }
    }

    public mutating func filter(by query: String) {
        self.query = query
        guard highlighted == nil else { return }
        highlightedIdentifier = shown.first?.projectIdentifier
    }

    public mutating func moveHighlight(_ direction: MenuBarDirection) {
        let shown = shown
        guard let index = shown.firstIndex(where: { $0.projectIdentifier == highlightedIdentifier }) else { return }
        let step = direction == .down ? 1 : shown.count - 1
        highlightedIdentifier = shown[(index + step) % shown.count].projectIdentifier
    }
}
