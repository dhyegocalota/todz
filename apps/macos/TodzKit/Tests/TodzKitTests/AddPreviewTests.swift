import Testing
@testable import TodzKit

@Suite struct AddPreviewTests {
    @Test func oneTitleInOneWorkspaceIsAddedAtOnce() {
        #expect(!AddPreview.isNeeded(titleCount: 1, choosesDestination: false))
    }

    @Test func oneTitleWithSeveralWorkspacesAsksForTheDestination() {
        #expect(AddPreview.isNeeded(titleCount: 1, choosesDestination: true))
    }

    @Test func aListIsPreviewedWhateverTheWorkspaces() {
        #expect(AddPreview.isNeeded(titleCount: 3, choosesDestination: false))
        #expect(AddPreview.isNeeded(titleCount: 3, choosesDestination: true))
    }

    @Test func aShortListIsShownWhole() {
        let preview = AddPreview(titles: ["a", "b", "c"])
        #expect(preview.shown == ["a", "b", "c"])
        #expect(preview.hiddenCount == 0)
    }

    @Test func aLongListShowsTheFirstFiveAndCountsTheRest() {
        let titles = (1...11).map { "task \($0)" }
        let preview = AddPreview(titles: titles)
        #expect(preview.shown == Array(titles.prefix(5)))
        #expect(preview.hiddenCount == 6)
    }

    @Test func aListOfExactlyTheLimitHidesNothing() {
        let preview = AddPreview(titles: (1...5).map { "task \($0)" })
        #expect(preview.shown.count == 5)
        #expect(preview.hiddenCount == 0)
    }
}
