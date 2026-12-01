public enum NoteExcerptPart: Codable, Equatable, Sendable {
    case text(String)
    case diagram
}

public struct NoteExcerpt: Codable, Equatable, Sendable {
    public static let maxLength = 160

    public let parts: [NoteExcerptPart]

    public static func of(markdown: String?) -> NoteExcerpt? {
        fatalError("NoteExcerpt is not implemented")
    }

    public func text(diagramWord: String) -> String {
        fatalError("NoteExcerpt is not implemented")
    }
}
