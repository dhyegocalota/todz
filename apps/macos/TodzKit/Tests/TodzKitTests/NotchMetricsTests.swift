import CoreGraphics
import Testing
@testable import TodzKit

private let screenWidth: CGFloat = 1512
private let screenHeight: CGFloat = 982
private let notchHeight: CGFloat = 32
private let sideAreaWidth: CGFloat = 656
private let notchWidth = screenWidth - 2 * sideAreaWidth
private let menuBarHeight: CGFloat = 32
private let tallVisibleHeight = screenHeight - menuBarHeight
private let shortVisibleHeight: CGFloat = 400
private let secondScreenOriginX = screenWidth

private func notchedScreen(originX: CGFloat = 0, visibleHeight: CGFloat = tallVisibleHeight) -> NotchScreen {
    NotchScreen(
        frame: CGRect(x: originX, y: 0, width: screenWidth, height: screenHeight),
        visibleFrame: CGRect(x: originX, y: 0, width: screenWidth, height: visibleHeight),
        safeAreaTop: notchHeight,
        auxiliaryTopLeftWidth: sideAreaWidth,
        auxiliaryTopRightWidth: sideAreaWidth
    )
}

private let flatScreen = NotchScreen(
    frame: CGRect(x: 0, y: 0, width: 1920, height: 1080),
    visibleFrame: CGRect(x: 0, y: 0, width: 1920, height: 1055),
    safeAreaTop: 0,
    auxiliaryTopLeftWidth: nil,
    auxiliaryTopRightWidth: nil
)

private func frames(of screen: NotchScreen) throws -> NotchFrames {
    try #require(NotchMetrics.frames(for: screen))
}

@Suite struct NotchMetricsTests {
    @Test func theCollapsedFrameIsExactlyTheHardwareNotchFlushWithTheTop() throws {
        let collapsed = try frames(of: notchedScreen()).collapsed
        #expect(collapsed == CGRect(x: sideAreaWidth, y: screenHeight - notchHeight, width: notchWidth, height: notchHeight))
    }

    @Test func thePeekIsWiderByEightyOnEachSideAndThirtyTwoTaller() throws {
        let peek = try frames(of: notchedScreen()).peek
        #expect(peek == CGRect(x: sideAreaWidth - 80, y: screenHeight - notchHeight - 32, width: notchWidth + 160, height: notchHeight + 32))
    }

    @Test func theExpandedFrameIs440WideCentredAndCappedAt560BelowTheNotch() throws {
        let expanded = try frames(of: notchedScreen()).expanded
        let expectedHeight = notchHeight + 560
        #expect(expanded == CGRect(x: screenWidth / 2 - 220, y: screenHeight - expectedHeight, width: 440, height: expectedHeight))
    }

    @Test func theExpandedHeightIsSixtyPercentOfAShortVisibleFrame() throws {
        let expanded = try frames(of: notchedScreen(visibleHeight: shortVisibleHeight)).expanded
        #expect(expanded.height == notchHeight + 0.6 * shortVisibleHeight)
    }

    @Test func everyFrameTouchesTheTopEdgeOfTheScreen() throws {
        let all = try frames(of: notchedScreen())
        let tops = NotchStage.allCases.map { all.frame(of: $0).maxY }
        #expect(tops == Array(repeating: screenHeight, count: NotchStage.allCases.count))
    }

    @Test func aScreenOnTheRightOfTheFirstPlacesTheNotchInItsOwnSpace() throws {
        let collapsed = try frames(of: notchedScreen(originX: secondScreenOriginX)).collapsed
        #expect(collapsed.minX == secondScreenOriginX + sideAreaWidth)
    }

    @Test func aScreenWithoutAnInsetOrWithoutAuxiliaryAreasHasNoNotch() {
        let insetOnly = NotchScreen(frame: flatScreen.frame, visibleFrame: flatScreen.visibleFrame, safeAreaTop: notchHeight, auxiliaryTopLeftWidth: nil, auxiliaryTopRightWidth: nil)
        let areasOnly = NotchScreen(frame: flatScreen.frame, visibleFrame: flatScreen.visibleFrame, safeAreaTop: 0, auxiliaryTopLeftWidth: sideAreaWidth, auxiliaryTopRightWidth: sideAreaWidth)
        #expect(NotchMetrics.frames(for: flatScreen) == nil)
        #expect(NotchMetrics.frames(for: insetOnly) == nil)
        #expect(NotchMetrics.frames(for: areasOnly) == nil)
    }

    @Test func theNotchDisplayIsTheOnlyOneChosenAmongSeveral() {
        let notched = notchedScreen(originX: secondScreenOriginX)
        #expect(NotchMetrics.notchScreen(among: [flatScreen, notched]) == notched)
        #expect(NotchMetrics.notchScreen(among: [flatScreen]) == nil)
        #expect(NotchMetrics.notchScreen(among: []) == nil)
    }

    @Test func theRadiiGrowWithTheStage() {
        #expect(NotchMetrics.radii(of: .collapsed) == NotchRadii(ear: 6, bottom: 8))
        #expect(NotchMetrics.radii(of: .peek) == NotchRadii(ear: 12, bottom: 16))
        #expect(NotchMetrics.radii(of: .expanded) == NotchRadii(ear: 16, bottom: 28))
    }
}
