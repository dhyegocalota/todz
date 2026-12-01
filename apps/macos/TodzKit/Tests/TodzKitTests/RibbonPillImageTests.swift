import AppKit
import Testing
@testable import TodzKit

private let accent = NSColor(srgbRed: 47.0 / 255, green: 91.0 / 255, blue: 1, alpha: 1)
private let stripSize = NSSize(width: 40, height: 14)
private let textWidth = 20.0
private let displayScale = 2.0
private let colourTolerance = 0.03
private let widthTolerance = 0.001
private let bytesPerPixel = 4
private let maximumChannel = 255.0
private let fullyRevealed = RibbonFrame(reveal: 1, offset: 0, duration: .milliseconds(33))
private let halfRevealed = RibbonFrame(reveal: 0.5, offset: 0, duration: .milliseconds(33))

private func whiteStrip() -> RibbonStrip {
    let image = NSImage(size: stripSize, flipped: false) { rect in
        NSColor.white.setFill()
        rect.fill()
        return true
    }
    return RibbonStrip(image: image, textWidth: textWidth)
}

private struct Pixel {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double
}

private func pixel(of image: NSImage, x: Int, y: Int) -> Pixel {
    guard let rendered = image.cgImage(forProposedRect: nil, context: nil, hints: nil), let data = rendered.dataProvider?.data, let bytes = CFDataGetBytePtr(data) else {
        preconditionFailure("the frame has pixel data")
    }
    let offset = y * rendered.bytesPerRow + x * bytesPerPixel
    let channels = (0 ..< bytesPerPixel).map { Double(bytes[offset + $0]) / maximumChannel }
    return Pixel(red: channels[0], green: channels[1], blue: channels[2], alpha: channels[3])
}

private func isWidth(_ image: NSImage, _ expected: Double) -> Bool {
    abs(image.size.width - expected) < widthTolerance
}

private func isClose(_ pixel: Pixel, _ colour: NSColor) -> Bool {
    guard let expected = colour.usingColorSpace(.sRGB) else { return false }
    let channels = [(pixel.red, expected.redComponent), (pixel.green, expected.greenComponent), (pixel.blue, expected.blueComponent)]
    return channels.allSatisfy { abs($0.0 - $0.1) < colourTolerance }
}

private func frame(_ ribbonFrame: RibbonFrame, isContrastIncreased: Bool = false) -> NSImage {
    RibbonPillImage.frame(strip: whiteStrip(), frame: ribbonFrame, displayScale: displayScale, accent: accent, isContrastIncreased: isContrastIncreased)
}

@Suite struct RibbonPillImageTests {
    @Test func theRibbonIsNeverATemplateImageSoMacOSKeepsItsColour() {
        #expect(!frame(fullyRevealed).isTemplate)
        #expect(!frame(halfRevealed).isTemplate)
    }

    @Test func thePillIsAtLeastEighteenPointsTallAndGrowsWithTheReveal() {
        let closed = frame(RibbonFrame(reveal: 0, offset: 0, duration: .milliseconds(33)))
        let half = frame(halfRevealed)
        let full = frame(fullyRevealed)
        let textOrigin = stripSize.width - textWidth
        #expect(full.size.height >= MenuBarLayout.ribbonPillHeight)
        #expect(isWidth(closed, MenuBarLayout.ribbonPillWidth(textOrigin: textOrigin, revealedWidth: 0)))
        #expect(isWidth(half, MenuBarLayout.ribbonPillWidth(textOrigin: textOrigin, revealedWidth: textWidth / 2)))
        #expect(isWidth(full, MenuBarLayout.ribbonPillWidth(textOrigin: textOrigin, revealedWidth: textWidth)))
    }

    @Test func thePillIsFilledWithTheBrandAccent() {
        let image = frame(fullyRevealed)
        let middleRow = Int(image.size.height * displayScale / 2)
        let insideTheLeftCap = Int(MenuBarLayout.ribbonPillInset * displayScale / 2)
        #expect(isClose(pixel(of: image, x: insideTheLeftCap, y: middleRow), accent))
    }

    @Test func theGlyphAndTheTextAreDrawnInWhiteInsideThePill() {
        let image = frame(fullyRevealed)
        let middleRow = Int(image.size.height * displayScale / 2)
        let insideTheGlyph = Int((MenuBarLayout.ribbonPillInset + 4) * displayScale)
        let insideTheText = Int((MenuBarLayout.ribbonPillInset + (stripSize.width - textWidth) + 4) * displayScale)
        #expect(isClose(pixel(of: image, x: insideTheGlyph, y: middleRow), .white))
        #expect(isClose(pixel(of: image, x: insideTheText, y: middleRow), .white))
    }

    @Test func theCornersOfThePillAreTransparentSoItReadsAsACapsule() {
        let image = frame(fullyRevealed)
        #expect(pixel(of: image, x: 0, y: 0).alpha == 0)
    }

    @Test func increaseContrastDarkensTheAccentByTheDarkeningFraction() {
        let image = frame(fullyRevealed, isContrastIncreased: true)
        let darkened = accent.blended(withFraction: MenuBarLayout.increasedContrastDarkening, of: .black)
        let middleRow = Int(image.size.height * displayScale / 2)
        let insideTheLeftCap = Int(MenuBarLayout.ribbonPillInset * displayScale / 2)
        #expect(darkened.map { isClose(pixel(of: image, x: insideTheLeftCap, y: middleRow), $0) } == true)
        #expect(!isClose(pixel(of: image, x: insideTheLeftCap, y: middleRow), accent))
    }
}
