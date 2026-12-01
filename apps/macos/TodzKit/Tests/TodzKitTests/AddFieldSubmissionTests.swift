import Testing
@testable import TodzKit

@Suite struct AddFieldSubmissionTests {
    @Test(arguments: ["", "   ", "\n\t", "-\n- [ ]"])
    func aBlankFieldIsIgnored(text: String) {
        #expect(AddFieldSubmission.of(text: text) == .ignored)
    }

    @Test func aTypedTitleIsAcceptedAsTyped() {
        #expect(AddFieldSubmission.of(text: "Acme one") == .accepted(titles: ["Acme one"]))
    }

    @Test func severalLinesAreAcceptedAsOneTitleEach() {
        #expect(AddFieldSubmission.of(text: "- one\n- two") == .accepted(titles: ["one", "two"]))
    }

    @Test func aTitleOverTheLimitIsRefusedWithItsIssue() {
        let title = String(repeating: "a", count: TaskLimits.titleMaxLength + 1)
        #expect(AddFieldSubmission.of(text: title) == .refused(.titleTooLong))
    }

    @Test func moreLinesThanTheServerBatchAreRefused() {
        let text = (1...(TaskLimits.batchMaxSize + 1)).map { "- task \($0)" }.joined(separator: "\n")
        #expect(AddFieldSubmission.of(text: text) == .refused(.batchTooLarge))
    }

    @Test func exactlyTheServerBatchIsAccepted() {
        let text = (1...TaskLimits.batchMaxSize).map { "- task \($0)" }.joined(separator: "\n")
        #expect(AddFieldSubmission.of(text: text) == .accepted(titles: (1...TaskLimits.batchMaxSize).map { "task \($0)" }))
    }

    @Test func oneLineOverTheLimitRefusesTheWholeList() {
        let title = String(repeating: "a", count: TaskLimits.titleMaxLength + 1)
        #expect(AddFieldSubmission.of(text: "- one\n- \(title)\n- three") == .refused(.titleTooLong))
    }
}
