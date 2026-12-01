private let codeBlockMark = "<pre><code"
private let diagramMark = "<code class=\"language-mermaid\">"
private let lineBreak = "\n"

// NB ADR 0134: the page runs only the app's own scripts, loads nothing remote but https images, and keeps no referrer.
private let contentSecurityPolicy = [
    "default-src 'none'",
    "script-src \(NoteAsset.scheme):",
    "style-src \(NoteAsset.scheme): 'unsafe-inline'",
    "img-src https: data:",
    "base-uri 'none'",
    "form-action 'none'",
].joined(separator: "; ")

public enum NotePage {
    public static let heightMessage = "noteHeight"
    public static let address = "\(NoteAsset.scheme):///"

    public static func html(markdown: String) -> String {
        let body = NoteHTML.body(markdown: markdown)
        let head = [
            "<!doctype html>",
            "<html>",
            "<head>",
            "<meta charset=\"utf-8\">",
            "<meta http-equiv=\"Content-Security-Policy\" content=\"\(contentSecurityPolicy)\">",
            "<meta name=\"referrer\" content=\"no-referrer\">",
            "<meta name=\"color-scheme\" content=\"light dark\">",
            "<link rel=\"stylesheet\" href=\"\(NoteAsset.stylesheet.address)\">",
            "</head>",
            "<body>",
            body,
        ]
        let scripts = scriptAssets(body: body).map { "<script src=\"\($0.address)\"></script>" }
        return (head + scripts + ["</body>", "</html>"]).joined(separator: lineBreak)
    }

    private static func scriptAssets(body: String) -> [NoteAsset] {
        let needsHighlighter = body.contains(codeBlockMark)
        let needsDiagrams = body.contains(diagramMark)
        return [needsHighlighter ? .highlighter : nil, needsDiagrams ? .diagrams : nil, .script].compactMap(\.self)
    }
}
