public enum AddFieldSubmission: Equatable, Sendable {
    case ignored
    case refused(RuleIssue)
    case accepted(titles: [String])

    public static func of(text: String) -> AddFieldSubmission {
        .ignored
    }
}
