import Testing
@testable import TodzKit

private let first = TaskKey(projectIdentifier: "acme-inbox", number: 1)
private let second = TaskKey(projectIdentifier: "acme-inbox", number: 2)

private func expansion(opening key: TaskKey) -> TaskExpansion {
    var expansion = TaskExpansion()
    expansion.apply(.opened(key))
    return expansion
}

@Suite struct TaskExpansionTests {
    @Test func nothingIsOpenAtFirst() {
        let expansion = TaskExpansion()
        #expect(expansion.openTask == nil)
        #expect(!expansion.isEditingTitle)
        #expect(!expansion.isOpen(first))
    }

    @Test func openingATaskOpensItWithItsTitleInEditMode() {
        let expansion = expansion(opening: first)
        #expect(expansion.openTask == first)
        #expect(expansion.isEditingTitle)
        #expect(expansion.isOpen(first))
        #expect(!expansion.isOpen(second))
    }

    @Test func openingAnotherTaskReplacesTheOpenOne() {
        var expansion = expansion(opening: first)
        expansion.apply(.opened(second))
        #expect(expansion.openTask == second)
        #expect(expansion.isEditingTitle)
    }

    @Test func submittingTheTitleKeepsTheTaskOpenAndEndsTheEdit() {
        var expansion = expansion(opening: first)
        expansion.apply(.titleSubmitted)
        #expect(expansion.openTask == first)
        #expect(!expansion.isEditingTitle)
    }

    @Test func openingTheOpenTaskAgainEntersTitleEditingAgain() {
        var expansion = expansion(opening: first)
        expansion.apply(.titleSubmitted)
        expansion.apply(.opened(first))
        #expect(expansion.openTask == first)
        #expect(expansion.isEditingTitle)
    }

    @Test func submittingATitleWithNothingOpenChangesNothing() {
        var expansion = TaskExpansion()
        expansion.apply(.titleSubmitted)
        #expect(expansion == TaskExpansion())
    }

    @Test func escapeClosesTheOpenTask() {
        var expansion = expansion(opening: first)
        expansion.apply(.escaped)
        #expect(expansion == TaskExpansion())
    }

    @Test func escapeClosesAfterTheTitleWasSubmitted() {
        var expansion = expansion(opening: first)
        expansion.apply(.titleSubmitted)
        expansion.apply(.escaped)
        #expect(expansion == TaskExpansion())
    }

    @Test(arguments: [second, nil])
    func selectingAnotherTaskOrNothingCloses(selection: TaskKey?) {
        var expansion = expansion(opening: first)
        expansion.apply(.selected(selection))
        #expect(expansion == TaskExpansion())
    }

    @Test func selectingTheOpenTaskChangesNothing() {
        var expansion = expansion(opening: first)
        expansion.apply(.selected(first))
        #expect(expansion.openTask == first)
        #expect(expansion.isEditingTitle)
    }

    @Test func selectingTheOpenTaskKeepsAFinishedTitleEditFinished() {
        var expansion = expansion(opening: first)
        expansion.apply(.titleSubmitted)
        expansion.apply(.selected(first))
        #expect(expansion.openTask == first)
        #expect(!expansion.isEditingTitle)
    }
}
