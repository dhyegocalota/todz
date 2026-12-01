import cmark_gfm

private let diagramLanguage = "mermaid"
private let blockSeparator = " "

struct NoteExcerptCollector {
    private(set) var parts: [NoteExcerptPart] = []
    private var pendingText = ""

    static func parts(of document: UnsafeMutablePointer<cmark_node>) -> [NoteExcerptPart] {
        guard let iterator = cmark_iter_new(document) else { fatalError("cmark could not allocate an iterator") }
        defer { cmark_iter_free(iterator) }
        let steps = sequence(state: iterator) { iterator -> (event: cmark_event_type, node: UnsafeMutablePointer<cmark_node>)? in
            let event = cmark_iter_next(iterator)
            guard event != CMARK_EVENT_DONE, let node = cmark_iter_get_node(iterator) else { return nil }
            return (event, node)
        }
        var collector = steps.reduce(into: NoteExcerptCollector()) { collector, step in
            collector.take(event: step.event, node: step.node)
        }
        collector.flush()
        return collector.parts
    }

    private mutating func take(event: cmark_event_type, node: UnsafeMutablePointer<cmark_node>) {
        let isBlock = Int32(cmark_node_get_type(node).rawValue) & CMARK_NODE_TYPE_MASK == CMARK_NODE_TYPE_BLOCK
        let isLeavingBlock = event == CMARK_EVENT_EXIT && isBlock
        if isLeavingBlock { pendingText += blockSeparator }
        guard event == CMARK_EVENT_ENTER else { return }
        switch cmark_node_get_type(node) {
        case CMARK_NODE_TEXT, CMARK_NODE_CODE: pendingText += Self.literal(of: node)
        case CMARK_NODE_SOFTBREAK, CMARK_NODE_LINEBREAK, CMARK_NODE_HTML_INLINE: pendingText += blockSeparator
        case CMARK_NODE_CODE_BLOCK: takeCodeBlock(node)
        default: return
        }
    }

    private mutating func takeCodeBlock(_ node: UnsafeMutablePointer<cmark_node>) {
        let isDiagram = Self.language(of: node) == diagramLanguage
        guard isDiagram else {
            pendingText += blockSeparator + Self.literal(of: node) + blockSeparator
            return
        }
        flush()
        parts.append(.diagram)
    }

    private mutating func flush() {
        let visible = pendingText.filter { !Self.isInvisible($0) }
        let collapsed = visible.split(whereSeparator: \.isWhitespace).joined(separator: blockSeparator)
        pendingText = ""
        guard !collapsed.isEmpty else { return }
        parts.append(.text(collapsed))
    }

    private static func isInvisible(_ character: Character) -> Bool {
        character.unicodeScalars.allSatisfy { $0.properties.generalCategory == .format }
    }

    private static func literal(of node: UnsafeMutablePointer<cmark_node>) -> String {
        guard let literal = cmark_node_get_literal(node) else { return "" }
        return String(cString: literal)
    }

    private static func language(of node: UnsafeMutablePointer<cmark_node>) -> String? {
        guard let info = cmark_node_get_fence_info(node) else { return nil }
        return String(cString: info).split(whereSeparator: \.isWhitespace).first.map(String.init)
    }
}
