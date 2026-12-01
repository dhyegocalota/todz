import Testing
@testable import TodzKit

@Suite struct AddFlowStageTests {
    @Test func oneTitleInOneWorkspaceIsAddedAtOnce() {
        #expect(AddFlowStage.first(titleCount: 1, choosesDestination: false) == nil)
    }

    @Test func oneTitleWithSeveralWorkspacesAsksForTheDestination() {
        #expect(AddFlowStage.first(titleCount: 1, choosesDestination: true) == .destination)
    }

    @Test func aListIsPreviewedFirstWhateverTheWorkspaces() {
        #expect(AddFlowStage.first(titleCount: 3, choosesDestination: false) == .preview)
        #expect(AddFlowStage.first(titleCount: 3, choosesDestination: true) == .preview)
    }

    @Test func thePreviewLeadsToTheDestinationOnlyWhenThereIsAChoice() {
        #expect(AddFlowStage.preview.next(choosesDestination: true) == .destination)
        #expect(AddFlowStage.preview.next(choosesDestination: false) == nil)
    }

    @Test func theDestinationIsTheLastStage() {
        #expect(AddFlowStage.destination.next(choosesDestination: true) == nil)
    }
}

@Suite struct AddPreviewTests {
    @Test func aShortListIsShownWhole() {
        let preview = AddPreview(titles: ["a", "b", "c", "d", "e"])
        #expect(preview.shown == ["a", "b", "c", "d", "e"])
        #expect(preview.hiddenCount == 0)
    }

    @Test func aLongListShowsTheFirstEightAndCountsTheRest() {
        let titles = (1...11).map { "task \($0)" }
        let preview = AddPreview(titles: titles)
        #expect(preview.shown == Array(titles.prefix(8)))
        #expect(preview.hiddenCount == 3)
    }

    @Test func aListOfExactlyTheLimitHidesNothing() {
        let preview = AddPreview(titles: (1...8).map { "task \($0)" })
        #expect(preview.shown.count == 8)
        #expect(preview.hiddenCount == 0)
    }
}
