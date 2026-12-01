public struct AddPreview: Equatable, Sendable {
    public static let shownLimit = 5

    public let titles: [String]

    public init(titles: [String]) {
        self.titles = titles
    }

    public static func isNeeded(titleCount: Int, choosesDestination: Bool) -> Bool {
        titleCount > 1 || choosesDestination
    }

    public var shown: [String] {
        Array(titles.prefix(Self.shownLimit))
    }

    public var hiddenCount: Int {
        max(titles.count - Self.shownLimit, 0)
    }
}
