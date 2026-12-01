public enum AddFieldSubmission: Equatable, Sendable {
    case ignored
    case refused(RuleIssue)
    case accepted(titles: [String])

    public static func of(text: String) -> AddFieldSubmission {
        let titles = AddLines.titles(of: text)
        guard !titles.isEmpty else { return .ignored }
        guard let issue = RuleCheck.issue(ofBatch: titles) else { return .accepted(titles: titles) }
        return .refused(issue)
    }
}
