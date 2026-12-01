private let stylesheetMediaType = "text/css"
private let scriptMediaType = "text/javascript"

public enum NoteAsset: String, CaseIterable, Sendable {
    case stylesheet = "note.css"
    case highlighter = "highlight.min.js"
    case diagrams = "mermaid.min.js"
    case script = "note.js"

    public static let scheme = "todz-note"

    public var address: String {
        "\(Self.scheme):///\(rawValue)"
    }

    public var mediaType: String {
        guard self == .stylesheet else { return scriptMediaType }
        return stylesheetMediaType
    }
}
