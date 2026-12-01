public struct AddPreview: Equatable, Sendable {
    public static let shownLimit = 8

    public let titles: [String]

    public init(titles: [String]) {
        self.titles = titles
    }

    public var shown: [String] {
        Array(titles.prefix(Self.shownLimit))
    }

    public var hiddenCount: Int {
        max(titles.count - Self.shownLimit, 0)
    }
}
