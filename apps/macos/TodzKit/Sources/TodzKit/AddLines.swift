import Foundation

public enum AddLines {
    public static func titles(of text: String) -> [String] {
        let lines = text.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard lines.count > 1 else { return lines }
        return lines.map(withoutMarkers).filter { !$0.isEmpty }
    }

    private static func withoutMarkers(_ line: String) -> String {
        line.replacing(#/^(?:(?:[-*+•]|\d+[.)])(?:\s+|$))?(?:\[[ xX]\](?:\s+|$))?/#, with: "")
    }
}
