import Testing
@testable import TodzKit

private let callTheBank = TaskKey(projectIdentifier: "inbox", number: 1)

@Suite struct MenuBarFocusTests {
    @Test func aRowAndItsOpenTitleNameTheirTask() {
        #expect(MenuBarFocus.row(callTheBank).focusedTask == callTheBank)
        #expect(MenuBarFocus.openTitle(callTheBank).focusedTask == callTheBank)
    }

    @Test(arguments: [MenuBarFocus.composer, .doneToday])
    func theComposerAndTheDoneHeaderNameNoTask(focus: MenuBarFocus) {
        #expect(focus.focusedTask == nil)
    }

    @Test func anOpenTitleIsNotANavigationTargetSoArrowsLeaveForTheComposer() {
        let targets = MenuBarNavigation.targets(hasComposer: true, rows: [callTheBank], hasDoneToday: false, doneRows: [])
        #expect(!targets.contains(.openTitle(callTheBank)))
        #expect(MenuBarNavigation.next(from: .openTitle(callTheBank), direction: .down, in: targets) == .composer)
    }
}
