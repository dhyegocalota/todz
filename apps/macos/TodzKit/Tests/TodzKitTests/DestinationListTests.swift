import Testing
@testable import TodzKit

private let acmeInbox = DestinationOption(projectIdentifier: "acme-inbox", workspaceName: "Acme", projectName: "Inbox")
private let acmePlan = DestinationOption(projectIdentifier: "acme-plan", workspaceName: "Acme", projectName: "Plan")
private let betaInbox = DestinationOption(projectIdentifier: "beta-inbox", workspaceName: "Beta", projectName: "Inbox")
private let options = [acmeInbox, acmePlan, betaInbox]

@Suite struct DestinationListTests {
    @Test func anOptionIsLabelledWorkspaceThenProject() {
        #expect(betaInbox.label == "Beta › Inbox")
    }

    @Test func thePreselectedOptionIsHighlightedAndEveryOptionShown() {
        let list = DestinationList(options: options, preselected: "acme-plan")
        #expect(list.shown == options)
        #expect(list.highlighted == acmePlan)
    }

    @Test func anUnknownPreselectionHighlightsTheFirstOption() {
        let list = DestinationList(options: options, preselected: "gone-inbox")
        #expect(list.highlighted == acmeInbox)
    }

    @Test func typingFiltersByEveryWordIgnoringCaseAndAccents() {
        var list = DestinationList(options: options, preselected: "acme-inbox")
        list.filter(by: "pla")
        #expect(list.shown == [acmePlan])
        list.filter(by: "BETA in")
        #expect(list.shown == [betaInbox])
        list.filter(by: "inbox")
        #expect(list.shown == [acmeInbox, betaInbox])
        list.filter(by: "zzz")
        #expect(list.shown.isEmpty)
        #expect(list.highlighted == nil)
    }

    @Test func filteringKeepsTheHighlightWhileItStaysShownAndOtherwiseTakesTheFirstShown() {
        var list = DestinationList(options: options, preselected: "beta-inbox")
        list.filter(by: "inbox")
        #expect(list.highlighted == betaInbox)
        list.filter(by: "plan")
        #expect(list.highlighted == acmePlan)
    }

    @Test func clearingTheQueryShowsEveryOptionAgain() {
        var list = DestinationList(options: options, preselected: "acme-inbox")
        list.filter(by: "plan")
        list.filter(by: "")
        #expect(list.shown == options)
    }

    @Test func theArrowKeysMoveTheHighlightAndWrapAtBothEnds() {
        var list = DestinationList(options: options, preselected: "acme-inbox")
        list.moveHighlight(.up)
        #expect(list.highlighted == betaInbox)
        list.moveHighlight(.down)
        #expect(list.highlighted == acmeInbox)
        list.moveHighlight(.down)
        #expect(list.highlighted == acmePlan)
    }

    @Test func theArrowKeysMoveWithinTheFilteredOptions() {
        var list = DestinationList(options: options, preselected: "acme-inbox")
        list.filter(by: "inbox")
        list.moveHighlight(.down)
        #expect(list.highlighted == betaInbox)
    }

    @Test func theArrowKeysDoNothingWhenNothingIsShown() {
        var list = DestinationList(options: options, preselected: "acme-inbox")
        list.filter(by: "zzz")
        list.moveHighlight(.down)
        #expect(list.highlighted == nil)
    }
}
