public enum AddFieldSubmission: Equatable, Sendable {
    case ignored
    case refused(RuleIssue)
    case accepted(titles: [String])

    public static func of(text: String) -> AddFieldSubmission {
        let titles = AddLines.titles(of: text)
        guard !titles.isEmpty else { return .ignored }
        guard let issue = titles.lazy.compactMap(TextCheck.issue(ofTitle:)).first else { return .accepted(titles: titles) }
        return .refused(issue)
    }
}
