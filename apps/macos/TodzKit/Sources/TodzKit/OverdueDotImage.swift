import AppKit

private let contextFailure = "an sRGB bitmap context of a frame's size always exists"
private let imageFailure = "a bitmap context always yields an image"
private let bitsPerComponent = 8

public enum OverdueDotImage {
    // NB ADR 0147: while a task is overdue the item is one non-template image, the template's alpha filled with the bar's ink plus the dot.
    public static func composite(template: NSImage, ink: NSColor, isDarkBar: Bool, isContrastIncreased: Bool, displayScale: CGFloat) -> NSImage {
        let glyphRect = NSRect(origin: .zero, size: template.size)
        let dotRect = OverdueDot.frame(besideContentOf: template.size, isContrastIncreased: isContrastIncreased)
        let size = NSSize(width: dotRect.maxX, height: template.size.height)
        let context = bitmapContext(size: size, displayScale: displayScale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        template.draw(in: glyphRect, from: .zero, operation: .sourceOver, fraction: 1)
        ink.setFill()
        glyphRect.fill(using: .sourceIn)
        drawDot(in: dotRect, context: context, ink: ink, isDarkBar: isDarkBar, isContrastIncreased: isContrastIncreased)
        NSGraphicsContext.restoreGraphicsState()
        guard let rendered = context.makeImage() else { preconditionFailure(imageFailure) }
        let image = NSImage(cgImage: rendered, size: size)
        image.isTemplate = false
        return image
    }

    private static func drawDot(in rect: CGRect, context: CGContext, ink: NSColor, isDarkBar: Bool, isContrastIncreased: Bool) {
        let fill = OverdueDot.color(isDark: isDarkBar, isContrastIncreased: isContrastIncreased)
        guard isContrastIncreased else {
            context.setFillColor(fill.cgColor)
            context.fillEllipse(in: rect)
            return
        }
        context.setFillColor(ink.cgColor)
        context.fillEllipse(in: rect)
        context.setFillColor(fill.cgColor)
        context.fillEllipse(in: rect.insetBy(dx: OverdueDot.ringWidth, dy: OverdueDot.ringWidth))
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
