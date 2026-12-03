import CoreGraphics
import Testing
@testable import TodzKit

private let screenWidth: CGFloat = 1512
private let screenHeight: CGFloat = 982
private let notchHeight: CGFloat = 32
private let sideAreaWidth: CGFloat = 656
private let narrowAreaWidth: CGFloat = 20
private let earExtension: CGFloat = 36
private let earFlare: CGFloat = 6
private let earBody = earExtension - earFlare
private let collapsedWidth = screenWidth - 2 * sideAreaWidth + 2 * earExtension

private func notchedScreen(leftWidth: CGFloat = sideAreaWidth, rightWidth: CGFloat = sideAreaWidth) -> NotchScreen {
    NotchScreen(
        frame: CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight),
        visibleFrame: CGRect(x: 0, y: 0, width: screenWidth, height: screenHeight - notchHeight),
        safeAreaTop: notchHeight,
        auxiliaryTopLeftWidth: leftWidth,
        auxiliaryTopRightWidth: rightWidth
    )
}

private let flatScreen = NotchScreen(
    frame: CGRect(x: 0, y: 0, width: 1920, height: 1080),
    visibleFrame: CGRect(x: 0, y: 0, width: 1920, height: 1055),
    safeAreaTop: 0,
    auxiliaryTopLeftWidth: nil,
    auxiliaryTopRightWidth: nil
)

@Suite struct NotchEarsTests {
    @Test func theEarsWidenTheCollapsedFrameByThirtySixPointsOnEachSide() throws {
        let frames = try #require(NotchMetrics.frames(for: notchedScreen(), showsEars: true))
        #expect(frames.collapsed == CGRect(x: sideAreaWidth - earExtension, y: screenHeight - notchHeight, width: collapsedWidth, height: notchHeight))
    }

    @Test func withoutEarsTheFramesAreUnchanged() {
        #expect(NotchMetrics.frames(for: notchedScreen(), showsEars: false) == NotchMetrics.frames(for: notchedScreen()))
    }

    @Test func noNotchMeansNoEars() {
        #expect(NotchMetrics.frames(for: flatScreen, showsEars: true) == nil)
        #expect(NotchMetrics.ears(in: flatScreen, isRightToLeft: false) == nil)
    }

    @Test func aNarrowAuxiliaryAreaClampsBothEars() throws {
        let narrow = notchedScreen(leftWidth: narrowAreaWidth)
        let plain = try #require(NotchMetrics.frames(for: narrow))
        let eared = try #require(NotchMetrics.frames(for: narrow, showsEars: true))
        #expect(eared.collapsed == CGRect(x: plain.collapsed.minX - narrowAreaWidth, y: plain.collapsed.minY, width: plain.collapsed.width + 2 * narrowAreaWidth, height: notchHeight))
    }

    @Test func thePeekStillContainsTheEaredCollapsedFrame() throws {
        let frames = try #require(NotchMetrics.frames(for: notchedScreen(), showsEars: true))
        #expect(frames.peek.contains(frames.collapsed))
    }

    @Test func theRingTakesTheLeftSlotAndTheCountTheRightInLeftToRight() throws {
        let ears = try #require(NotchMetrics.ears(in: notchedScreen(), isRightToLeft: false))
        #expect(ears.ring == CGRect(x: earFlare, y: 0, width: earBody, height: notchHeight))
        #expect(ears.count == CGRect(x: collapsedWidth - earFlare - earBody, y: 0, width: earBody, height: notchHeight))
    }

    @Test func rightToLeftSwapsTheSlots() throws {
        let ears = try #require(NotchMetrics.ears(in: notchedScreen(), isRightToLeft: true))
        #expect(ears.ring == CGRect(x: collapsedWidth - earFlare - earBody, y: 0, width: earBody, height: notchHeight))
        #expect(ears.count == CGRect(x: earFlare, y: 0, width: earBody, height: notchHeight))
    }

    @Test func theEarConstantsAreThoseOfTheSpec() {
        #expect(NotchMetrics.earExtension == earExtension)
        #expect(NotchMetrics.earRingDiameter == 18)
        #expect(NotchMetrics.earRingLineWidth == 2.5)
    }
}
