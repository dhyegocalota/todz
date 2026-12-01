public struct AddPreview: Equatable, Sendable {
    public static let shownLimit = 8

    public let titles: [String]

    public init(titles: [String]) {
        self.titles = titles
    }

    public var shown: [String] {
        []
    }

    public var hiddenCount: Int {
        0
    }
}
