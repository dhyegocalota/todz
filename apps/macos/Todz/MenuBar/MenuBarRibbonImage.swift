import AppKit
import SwiftUI
import TodzKit

private let renderFailure = "a glyph and a line always render into an image"
private let glyphFailure = "the menu bar glyph ships in the asset catalog"
private let accentFailure = "the accent color ships in the asset catalog"
private let accentName = "AccentColor"
private let stripScale: CGFloat = 2

@MainActor enum MenuBarRibbonImage {
    // NB ADR 0131: the line is rendered once into a white strip and every frame is a crop of it on an opaque accent pill.
    static func strip(content: RibbonContent, isMotionReduced: Bool, isContrastIncreased: Bool) -> RibbonStrip {
        let maxTextWidth = isMotionReduced ? RibbonMotion.windowWidth : RibbonMotion.stripMaxWidth
        guard let glyph = NSImage(named: menuBarGlyphName) else { preconditionFailure(glyphFailure) }
        let line = Text(MenuBarCopy.ribbon(content))
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: maxTextWidth, alignment: .leading)
        let drawing = HStack(spacing: MenuBarLayout.glyphSpacing) {
            Image(menuBarGlyphName)
            line
                .offset(y: -MenuBarLayout.countRise)
        }
        .fontWeight(isContrastIncreased ? .semibold : .medium)
        .foregroundStyle(.white)
        let renderer = ImageRenderer(content: drawing)
        renderer.scale = stripScale
        guard let image = renderer.nsImage else { preconditionFailure(renderFailure) }
        image.isTemplate = false
        let textOrigin = MenuBarLayout.textOrigin(glyphWidth: glyph.size.width)
        return RibbonStrip(image: image, textWidth: image.size.width - textOrigin)
    }

    static func frame(strip: RibbonStrip, frame: RibbonFrame, displayScale: CGFloat, isContrastIncreased: Bool) -> NSImage {
        guard let accent = NSColor(named: accentName) else { preconditionFailure(accentFailure) }
        return RibbonPillImage.frame(strip: strip, frame: frame, displayScale: displayScale, accent: accent, isContrastIncreased: isContrastIncreased)
    }
}
