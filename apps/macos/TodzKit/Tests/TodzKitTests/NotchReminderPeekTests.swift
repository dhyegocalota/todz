import Testing
@testable import TodzKit

private func apply(_ events: [NotchEvent], to presence: NotchPresence = NotchPresence()) -> (presence: NotchPresence, plan: NotchTimerPlan) {
    var current = presence
    let plans = events.map { current.apply($0) }
    return (current, plans.last ?? .keep)
}

private let announcing = apply([.announcementArrived]).presence

@Suite struct NotchReminderPeekTests {
    @Test func theAnnouncementHoldsForFourSeconds() {
        #expect(NotchTimer.announceHold.delayMilliseconds == 4_000)
    }

    @Test func aReminderPeeksFromCollapsedWithoutFocusAndStartsTheHold() {
        let arrived = apply([.announcementArrived])
        #expect(arrived.presence.stage == .peek)
        #expect(arrived.presence.isAnnouncing)
        #expect(!arrived.presence.isKey)
        #expect(arrived.plan == .start(.announceHold))
    }

    @Test func theHoldElapsingCollapsesTheAnnouncement() {
        let elapsed = apply([.timerElapsed(.announceHold)], to: announcing)
        #expect(elapsed.presence.stage == .collapsed)
        #expect(!elapsed.presence.isAnnouncing)
        #expect(elapsed.plan == .cancel)
    }

    @Test func aPointerOnTheAnnouncementTurnsItIntoAnOrdinaryPeek() {
        let touched = apply([.pointerEntered], to: announcing)
        #expect(touched.presence.stage == .peek)
        #expect(!touched.presence.isAnnouncing)
        #expect(touched.plan == .start(.peekDwell))
        #expect(apply([.timerElapsed(.announceHold)], to: touched.presence).presence.stage == .peek)
    }

    @Test func anOpenNotchIgnoresAReminder() {
        let expanded = apply([.pointerEntered, .timerElapsed(.hoverIntent), .clickedInside]).presence
        let arrived = apply([.announcementArrived], to: expanded)
        #expect(arrived.presence == expanded)
        #expect(arrived.plan == .keep)
        let peeking = apply([.pointerEntered, .timerElapsed(.hoverIntent)]).presence
        #expect(apply([.announcementArrived], to: peeking).presence == peeking)
    }

    @Test func aClickOnTheAnnouncementOpensTheNotch() {
        let clicked = apply([.clickedInside], to: announcing)
        #expect(clicked.presence.stage == .expanded)
        #expect(!clicked.presence.isAnnouncing)
    }
}
