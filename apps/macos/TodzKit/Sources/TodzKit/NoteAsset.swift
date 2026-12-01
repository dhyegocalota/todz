public enum NoteAsset: String, CaseIterable, Sendable {
    case stylesheet = "note.css"
    case highlighter = "highlight.min.js"
    case diagrams = "mermaid.min.js"
    case script = "note.js"

    public static let scheme = "todz-note"

    public var mediaType: String {
        fatalError("NoteAsset is not implemented")
    }
}
