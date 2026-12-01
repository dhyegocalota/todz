import AppKit

private let contextFailure = "an sRGB bitmap context of a frame's size always exists"
private let imageFailure = "a bitmap context always yields an image"
private let darkeningFailure = "an sRGB accent blends with black"
private let bitsPerComponent = 8

public enum RibbonPillImage {
    // NB ADR 0131: the ribbon is an opaque accent pill with the glyph and the line drawn in white, so it is never a template image and carries its own background on any menu bar.
    public static func frame(strip: RibbonStrip, frame: RibbonFrame, displayScale: CGFloat, accent: NSColor, isContrastIncreased: Bool) -> NSImage {
        let shownTextWidth = min(strip.textWidth, RibbonMotion.windowWidth)
        let revealedWidth = shownTextWidth * frame.reveal
        let pillWidth = MenuBarLayout.ribbonPillWidth(textOrigin: strip.textOrigin, revealedWidth: revealedWidth)
        let stripHeight = strip.image.size.height
        let size = NSSize(width: pillWidth, height: max(stripHeight, MenuBarLayout.ribbonPillHeight))
        let contentY = (size.height - stripHeight) / 2
        let inset = MenuBarLayout.ribbonPillInset
        let glyphSource = NSRect(x: 0, y: 0, width: strip.textOrigin, height: stripHeight)
        let glyphTarget = NSRect(x: inset, y: contentY, width: strip.textOrigin, height: stripHeight)
        let textSource = NSRect(x: strip.textOrigin + frame.offset, y: 0, width: revealedWidth, height: stripHeight)
        let textTarget = NSRect(x: inset + strip.textOrigin, y: contentY, width: revealedWidth, height: stripHeight)
        let context = bitmapContext(size: size, displayScale: displayScale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        let pillRect = NSRect(x: 0, y: (size.height - MenuBarLayout.ribbonPillHeight) / 2, width: pillWidth, height: MenuBarLayout.ribbonPillHeight)
        context.setFillColor(fill(accent: accent, isContrastIncreased: isContrastIncreased).cgColor)
        context.addPath(CGPath(roundedRect: pillRect, cornerWidth: pillRect.height / 2, cornerHeight: pillRect.height / 2, transform: nil))
        context.fillPath()
        strip.image.draw(in: glyphTarget, from: glyphSource, operation: .sourceOver, fraction: 1)
        if revealedWidth > 0 {
            strip.image.draw(in: textTarget, from: textSource, operation: .sourceOver, fraction: frame.reveal)
        }
        NSGraphicsContext.restoreGraphicsState()
        guard let rendered = context.makeImage() else { preconditionFailure(imageFailure) }
        let image = NSImage(cgImage: rendered, size: size)
        image.isTemplate = false
        return image
    }

    private static func fill(accent: NSColor, isContrastIncreased: Bool) -> NSColor {
        guard isContrastIncreased else { return accent }
        guard let darkened = accent.blended(withFraction: MenuBarLayout.increasedContrastDarkening, of: .black) else { preconditionFailure(darkeningFailure) }
        return darkened
    }

    private static func bitmapContext(size: NSSize, displayScale: CGFloat) -> CGContext {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                  data: nil,
                  width: Int((size.width * displayScale).rounded(.up)),
                  height: Int((size.height * displayScale).rounded(.up)),
                  bitsPerComponent: bitsPerComponent,
                  bytesPerRow: 0,
                  space: space,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              )
        else { preconditionFailure(contextFailure) }
        context.scaleBy(x: displayScale, y: displayScale)
        return context
    }
}
