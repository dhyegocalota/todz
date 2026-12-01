enum RuleCheck {
    static func issue(ofBatch titles: [String]) -> RuleIssue? {
        guard titles.count <= TaskLimits.batchMaxSize else { return .batchTooLarge }
        return titles.lazy.compactMap(TextCheck.issue(ofTitle:)).first
    }
}
