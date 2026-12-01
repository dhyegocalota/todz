import Testing
@testable import TodzKit

private let everyTimer: [NotchTimer] = [.hoverIntent, .peekDwell, .exitGrace]

private func apply(_ events: [NotchEvent], to presence: NotchPresence = NotchPresence()) -> (presence: NotchPresence, plan: NotchTimerPlan) {
    var current = presence
    let plans = events.map { current.apply($0) }
    return (current, plans.last ?? .keep)
}

private let peeking = apply([.pointerEntered, .timerElapsed(.hoverIntent)]).presence
private let expandedWithoutFocus = apply([.timerElapsed(.peekDwell)], to: peeking).presence
private let expandedWithFocus = apply([.clickedInside], to: peeking).presence

@Suite struct NotchPresenceTests {
    @Test func theTimersWaitTheIntentTheDwellAndTheGrace() {
        #expect(everyTimer.map(\.delayMilliseconds) == [250, 400, 300])
    }

    @Test func aPointerOnTheNotchStartsTheIntentTimer() {
        let entered = apply([.pointerEntered])
        #expect(entered.plan == .start(.hoverIntent))
        #expect(entered.presence.stage == .collapsed)
    }

    @Test func thePointerLeavingBeforeTheIntentCancelsIt() {
        let left = apply([.pointerEntered, .pointerExited])
        #expect(left.plan == .cancel)
        #expect(left.presence.stage == .collapsed)
    }

    @Test func theIntentElapsingWithThePointerInsidePeeksAndStartsTheDwell() {
        let peek = apply([.pointerEntered, .timerElapsed(.hoverIntent)])
        #expect(peek.presence.stage == .peek)
        #expect(!peek.presence.isKey)
        #expect(peek.plan == .start(.peekDwell))
    }

    @Test func theIntentElapsingAfterThePointerLeftChangesNothing() {
        let late = apply([.timerElapsed(.hoverIntent)])
        #expect(late.presence.stage == .collapsed)
    }

    @Test func theDwellElapsingOnThePeekExpandsWithoutTakingFocus() {
        let expanded = apply([.timerElapsed(.peekDwell)], to: peeking)
        #expect(expanded.presence.stage == .expanded)
        #expect(!expanded.presence.isKey)
        #expect(expanded.plan == .cancel)
    }

    @Test func aClickOnTheCollapsedNotchExpandsAndTakesFocus() {
        let clicked = apply([.clickedInside])
        #expect(clicked.presence.stage == .expanded)
        #expect(clicked.presence.isKey)
    }

    @Test func aClickOnThePeekExpandsAndTakesFocus() {
        #expect(expandedWithFocus.stage == .expanded)
        #expect(expandedWithFocus.isKey)
    }

    @Test func aClickInsideAnExpandedPanelTakesFocus() {
        let clicked = apply([.clickedInside], to: expandedWithoutFocus)
        #expect(clicked.presence.isKey)
    }

    @Test func thePointerLeavingThePeekStartsTheGraceAndTheGraceCollapsesIt() {
        let left = apply([.pointerExited], to: peeking)
        #expect(left.plan == .start(.exitGrace))
        let collapsed = apply([.timerElapsed(.exitGrace)], to: left.presence)
        #expect(collapsed.presence.stage == .collapsed)
    }

    @Test func comingBackWithinTheGraceKeepsThePeekAndRestartsTheDwell() {
        let left = apply([.pointerExited], to: peeking).presence
        let back = apply([.pointerEntered], to: left)
        #expect(back.presence.stage == .peek)
        #expect(back.plan == .start(.peekDwell))
    }

    @Test func thePointerLeavingAnExpandedPanelThatIsNotKeyCollapsesAfterTheGrace() {
        let left = apply([.pointerExited], to: expandedWithoutFocus)
        #expect(left.plan == .start(.exitGrace))
        #expect(apply([.timerElapsed(.exitGrace)], to: left.presence).presence.stage == .collapsed)
    }

    @Test func thePointerLeavingAKeyPanelCollapsesAfterTheGraceWhenNothingIsHeld() {
        let left = apply([.pointerExited], to: expandedWithFocus)
        #expect(left.plan == .start(.exitGrace))
        #expect(apply([.timerElapsed(.exitGrace)], to: left.presence).presence.stage == .collapsed)
    }

    @Test func whileTheInputIsHeldThePointerLeavingStartsNoTimer() {
        let held = apply([.inputHoldChanged(isHeld: true), .pointerExited], to: expandedWithFocus)
        #expect(held.plan == .keep)
        #expect(held.presence.stage == .expanded)
    }

    @Test func aGraceThatElapsesWhileTheInputIsHeldDoesNotCollapse() {
        let left = apply([.pointerExited], to: expandedWithFocus).presence
        let held = apply([.inputHoldChanged(isHeld: true), .timerElapsed(.exitGrace)], to: left)
        #expect(held.presence.stage == .expanded)
    }

    @Test func releasingTheInputWithThePointerOutStartsTheGrace() {
        let held = apply([.inputHoldChanged(isHeld: true), .pointerExited], to: expandedWithFocus).presence
        let released = apply([.inputHoldChanged(isHeld: false)], to: held)
        #expect(released.plan == .start(.exitGrace))
    }

    @Test func releasingTheInputWithThePointerInsideKeepsThePanel() {
        let held = apply([.inputHoldChanged(isHeld: true)], to: expandedWithFocus).presence
        let released = apply([.inputHoldChanged(isHeld: false)], to: held)
        #expect(released.plan == .keep)
    }

    @Test func theGraceElapsingWhileThePointerIsBackInsideDoesNotCollapse() {
        let left = apply([.pointerExited], to: expandedWithFocus).presence
        let back = apply([.pointerEntered, .timerElapsed(.exitGrace)], to: left)
        #expect(back.presence.stage == .expanded)
    }

    @Test func escapeCollapsesAKeyPanelAndDoesNothingToAPanelThatIsNotKey() {
        let escaped = apply([.escapePressed], to: expandedWithFocus)
        #expect(escaped.presence.stage == .collapsed)
        #expect(!escaped.presence.isKey)
        #expect(apply([.escapePressed], to: expandedWithoutFocus).presence.stage == .expanded)
    }

    @Test func aClickOutsideCollapsesAPeekAnExpandedPanelAndAHeldInput() {
        let held = apply([.inputHoldChanged(isHeld: true)], to: expandedWithFocus).presence
        #expect(apply([.clickedOutside], to: peeking).presence.stage == .collapsed)
        #expect(apply([.clickedOutside], to: expandedWithoutFocus).presence.stage == .collapsed)
        #expect(apply([.clickedOutside], to: held).presence.stage == .collapsed)
    }

    @Test func aCloseRequestCollapsesEvenAPanelThatIsNotKey() {
        #expect(apply([.closeRequested], to: expandedWithoutFocus).presence.stage == .collapsed)
    }

    @Test func hidingCollapsesCancelsTheTimerAndForgetsTheFocusAndThePointer() {
        let hidden = apply([.hidden], to: expandedWithFocus)
        #expect(hidden.presence == NotchPresence())
        #expect(hidden.plan == .cancel)
    }

    @Test func collapsingForgetsTheFocusAndTheHeldInput() {
        let held = apply([.inputHoldChanged(isHeld: true), .clickedOutside], to: expandedWithFocus).presence
        #expect(!held.isKey)
        #expect(!held.isInputHeld)
    }

    @Test(arguments: [
        NotchEvent.timerElapsed(.hoverIntent), .timerElapsed(.peekDwell), .timerElapsed(.exitGrace),
        .pointerExited, .clickedOutside, .escapePressed, .closeRequested, .inputHoldChanged(isHeld: true),
        .inputHoldChanged(isHeld: false), .hidden,
    ]) func noEventWithoutAPointerOrAClickOpensTheNotch(event: NotchEvent) {
        #expect(apply([event]).presence.stage == .collapsed)
    }

    @Test func aPointerThatNeverRestsLongEnoughNeverOpensIt() {
        let passing = apply([.pointerEntered, .pointerExited, .pointerEntered, .pointerExited])
        #expect(passing.presence.stage == .collapsed)
    }
}
