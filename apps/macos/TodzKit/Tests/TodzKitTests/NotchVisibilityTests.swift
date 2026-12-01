import CoreGraphics
import Testing
@testable import TodzKit

private let screen = NotchScreen(
    frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
    visibleFrame: CGRect(x: 0, y: 0, width: 1512, height: 950),
    safeAreaTop: 32,
    auxiliaryTopLeftWidth: 656,
    auxiliaryTopRightWidth: 656
)
private let fullScreenWindow = screen.frame
private let maximisedWindow = screen.visibleFrame
private let smallWindow = CGRect(x: 100, y: 100, width: 800, height: 600)

@Suite struct NotchVisibilityTests {
    @Test func aWindowCoveringTheWholeDisplayIsAFullScreenSpace() {
        #expect(NotchVisibility.isFullScreen(screen: screen, windowFrames: [smallWindow, fullScreenWindow]))
    }

    @Test func aMaximisedWindowBelowTheMenuBarIsNotFullScreen() {
        #expect(!NotchVisibility.isFullScreen(screen: screen, windowFrames: [maximisedWindow, smallWindow]))
        #expect(!NotchVisibility.isFullScreen(screen: screen, windowFrames: []))
    }

    @Test func theNotchShowsWhenTheSwitchIsOnTheDisplayHasANotchAndNothingIsFullScreen() {
        #expect(NotchVisibility.isShown(isOn: true, screen: screen, windowFrames: [smallWindow]))
    }

    @Test func theNotchIsHiddenWhenTheSwitchIsOff() {
        #expect(!NotchVisibility.isShown(isOn: false, screen: screen, windowFrames: []))
    }

    @Test func theNotchIsHiddenWithoutANotchDisplay() {
        #expect(!NotchVisibility.isShown(isOn: true, screen: nil, windowFrames: []))
    }

    @Test func theNotchIsHiddenInAFullScreenSpace() {
        #expect(!NotchVisibility.isShown(isOn: true, screen: screen, windowFrames: [fullScreenWindow]))
    }
}
