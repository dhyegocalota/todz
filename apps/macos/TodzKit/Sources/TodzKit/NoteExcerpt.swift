import Foundation

private let partSeparator = " "
private let ellipsis = "…"

public enum NoteExcerptPart: Codable, Equatable, Sendable {
    case text(String)
    case diagram
}

public struct NoteExcerpt: Codable, Equatable, Sendable {
    public static let maxLength = 160

    public let parts: [NoteExcerptPart]

    public static func of(markdown: String?) -> NoteExcerpt? {
        guard let markdown else { return nil }
        let parts = NoteParser.parsed(markdown: markdown) { document, _ in NoteExcerptCollector.parts(of: document) }
        guard !parts.isEmpty else { return nil }
        return NoteExcerpt(parts: bounded(parts))
    }

    public func text(diagramWord: String) -> String {
        parts.map { part in
            switch part {
            case let .text(text): text
            case .diagram: diagramWord
            }
        }
        .joined(separator: partSeparator)
    }

    private static func bounded(_ parts: [NoteExcerptPart]) -> [NoteExcerptPart] {
        parts.reduce(into: (kept: [NoteExcerptPart](), remaining: maxLength)) { state, part in
            guard state.remaining > .zero else { return }
            guard case let .text(text) = part, text.count > state.remaining else {
                state.kept.append(part)
                state.remaining -= length(of: part)
                return
            }
            let shortened = text.prefix(state.remaining - ellipsis.count).trimmingCharacters(in: .whitespaces)
            state.kept.append(.text(shortened + ellipsis))
            state.remaining = .zero
        }
        .kept
    }

    private static func length(of part: NoteExcerptPart) -> Int {
        switch part {
        case let .text(text): text.count + partSeparator.count
        case .diagram: partSeparator.count
        }
    }
}
