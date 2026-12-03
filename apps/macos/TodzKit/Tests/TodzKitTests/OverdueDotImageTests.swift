import AppKit
import Testing
@testable import TodzKit

private let frameSize = NSSize(width: 40, height: 22)
private let displayScale: CGFloat = 2
private let colourTolerance = 0.03
private let widthTolerance = 0.001
private let bytesPerPixel = 4
private let maximumChannel = 255.0
private let gap = 1.5
private let dotDiameter = 6.0
private let contrastDotDiameter = 7.0
private let darkRed = NSColor(srgbRed: 1, green: 69.0 / 255, blue: 58.0 / 255, alpha: 1)
private let lightRed = NSColor(srgbRed: 1, green: 59.0 / 255, blue: 48.0 / 255, alpha: 1)
private let contrastRed = NSColor(srgbRed: 215.0 / 255, green: 0, blue: 21.0 / 255, alpha: 1)

private func glyphTemplate() -> NSImage {
    let image = NSImage(size: frameSize, flipped: false) { rect in
        NSColor.black.setFill()
        NSRect(x: 10, y: 0, width: 20, height: rect.height).fill()
        return true
    }
    image.isTemplate = true
    return image
}

private struct Pixel {
    let red: Double
    let green: Double
    let blue: Double
    let alpha: Double
}

private func pixel(of image: NSImage, x: Int, y: Int) -> Pixel {
    guard let rendered = image.cgImage(forProposedRect: nil, context: nil, hints: nil), let data = rendered.dataProvider?.data, let bytes = CFDataGetBytePtr(data) else {
        preconditionFailure("the composite has pixel data")
    }
    guard x < rendered.width, y < rendered.height else { return Pixel(red: 0, green: 0, blue: 0, alpha: 0) }
    let offset = y * rendered.bytesPerRow + x * bytesPerPixel
    let channels = (0 ..< bytesPerPixel).map { Double(bytes[offset + $0]) / maximumChannel }
    return Pixel(red: channels[0], green: channels[1], blue: channels[2], alpha: channels[3])
}

private func isClose(_ pixel: Pixel, _ colour: NSColor) -> Bool {
    guard let expected = colour.usingColorSpace(.sRGB) else { return false }
    let channels = [(pixel.red, expected.redComponent), (pixel.green, expected.greenComponent), (pixel.blue, expected.blueComponent)]
    return channels.allSatisfy { abs($0.0 - $0.1) < colourTolerance }
}

private func composite(isDarkBar: Bool, isContrastIncreased: Bool = false, ink: NSColor) -> NSImage {
    OverdueDotImage.composite(template: glyphTemplate(), ink: ink, isDarkBar: isDarkBar, isContrastIncreased: isContrastIncreased, displayScale: displayScale)
}

private func dotCentre(diameter: Double) -> (x: Int, y: Int) {
    (Int((frameSize.width + gap + diameter / 2) * displayScale), Int((diameter / 2) * displayScale))
}

@Suite struct OverdueDotImageTests {
    @Test func theCompositeIsNeverATemplateAndCarriesTheRedDot() {
        let image = composite(isDarkBar: true, ink: .white)
        let centre = dotCentre(diameter: dotDiameter)
        #expect(!image.isTemplate)
        #expect(isClose(pixel(of: image, x: centre.x, y: centre.y), darkRed))
    }

    @Test func theGlyphPixelsTakeTheInk() {
        let image = composite(isDarkBar: true, ink: .white)
        let glyph = pixel(of: image, x: Int(20 * displayScale), y: Int(11 * displayScale))
        #expect(isClose(glyph, .white))
        #expect(glyph.alpha > 0.99)
    }

    @Test func theLightBarUsesTheLightRed() {
        let image = composite(isDarkBar: false, ink: .black)
        let centre = dotCentre(diameter: dotDiameter)
        #expect(isClose(pixel(of: image, x: centre.x, y: centre.y), lightRed))
    }

    @Test func increaseContrastDarkensTheRedGrowsTheDotAndRingsIt() {
        let image = composite(isDarkBar: false, isContrastIncreased: true, ink: .black)
        let centre = dotCentre(diameter: contrastDotDiameter)
        let dotStart = Int((frameSize.width + gap) * displayScale)
        let dotRow = (dotStart ..< Int((frameSize.width + gap + contrastDotDiameter) * displayScale)).map { pixel(of: image, x: $0, y: centre.y) }
        #expect(isClose(pixel(of: image, x: centre.x, y: centre.y), contrastRed))
        #expect(dotRow.contains { isClose($0, .black) && $0.alpha > 0.99 })
        #expect(abs(image.size.width - (frameSize.width + gap + contrastDotDiameter)) < widthTolerance)
    }

    @Test func theImageGrowsByTheGapAndTheDotOnly() {
        let image = composite(isDarkBar: true, ink: .white)
        #expect(abs(image.size.width - (frameSize.width + gap + dotDiameter)) < widthTolerance)
        #expect(image.size.height == frameSize.height)
    }
}
