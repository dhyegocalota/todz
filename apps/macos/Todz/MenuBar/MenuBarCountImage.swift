import AppKit
import SwiftUI
import TodzKit

private let renderFailure = "a glyph and a count always render into an image"
private let accentFailure = "the accent color ships in the asset catalog"
private let accentName = "AccentColor"
private let pulseFlashOpacity = 0.35

@MainActor enum MenuBarCountImage {
    // NB ADR 0065: the status item drops SwiftUI alpha, so the glyph and the count are drawn into one template image with the count at the step's opacity.
    static func render(badgeText: String, opacity: Double, displayScale: CGFloat, overdue: OverdueDotStyle?) -> NSImage {
        let content = HStack(spacing: MenuBarLayout.glyphSpacing) {
            Image(menuBarGlyphName)
            Text(badgeText)
                .monospacedDigit()
                .offset(y: -MenuBarLayout.countRise)
                .opacity(opacity)
        }
        .foregroundStyle(.black)
        return template(of: content, displayScale: displayScale, overdue: overdue)
    }

    static func renderGlyph(displayScale: CGFloat, overdue: OverdueDotStyle?) -> NSImage {
        template(of: Image(menuBarGlyphName).foregroundStyle(.black), displayScale: displayScale, overdue: overdue)
    }

    // NB ADR 0106: a roll frame draws both counts in the width of the wider one, clipped to one line, so the item resizes only when the roll ends.
    // NB ADR 0142: a frame with a pulse is drawn white on an opaque accent pill and is not a template; a frame without one is the template count.
    static func renderRoll(presentation: CountRollPresentation, opacity: Double, displayScale: CGFloat, overdue: OverdueDotStyle?) -> NSImage {
        let frame = presentation.frame
        let isOutgoingWider = presentation.outgoing.count > presentation.incoming.count
        let widest = isOutgoingWider ? presentation.outgoing : presentation.incoming
        let rolling = HStack(spacing: MenuBarLayout.glyphSpacing) {
            Image(menuBarGlyphName)
            ZStack(alignment: .leading) {
                Text(widest).hidden()
                Text(presentation.outgoing)
                    .offset(y: -frame.outgoingRise)
                    .opacity(frame.outgoingOpacity)
                Text(presentation.incoming)
                    .offset(y: -frame.incomingRise)
                    .opacity(frame.incomingOpacity)
            }
            .monospacedDigit()
            .clipped()
            .offset(y: -MenuBarLayout.countRise)
            .opacity(opacity)
        }
        guard frame.pulse > 0 else { return template(of: rolling.foregroundStyle(.black), displayScale: displayScale, overdue: overdue) }
        return pill(of: rolling, pulse: frame.pulse, displayScale: displayScale)
    }

    private static func pill(of content: some View, pulse: Double, displayScale: CGFloat) -> NSImage {
        guard let accent = NSColor(named: accentName) else { preconditionFailure(accentFailure) }
        let pill = content
            .fontWeight(.medium)
            .foregroundStyle(.white)
            .padding(.horizontal, MenuBarLayout.countPillInset)
            .frame(height: MenuBarLayout.ribbonPillHeight)
            .background {
                Capsule().fill(Color(nsColor: accent))
                Capsule().fill(Color.white.opacity(pulse * pulseFlashOpacity))
            }
        let renderer = ImageRenderer(content: pill)
        renderer.scale = displayScale
        guard let image = renderer.nsImage else { preconditionFailure(renderFailure) }
        image.isTemplate = false
        return image
    }

    private static func template(of content: some View, displayScale: CGFloat, overdue: OverdueDotStyle?) -> NSImage {
        let renderer = ImageRenderer(content: content)
        renderer.scale = displayScale
        guard let image = renderer.nsImage else { preconditionFailure(renderFailure) }
        image.isTemplate = true
        guard let overdue else { return image }
        return OverdueDotImage.composite(template: image, ink: overdue.ink, isDarkBar: overdue.isDarkBar, isContrastIncreased: overdue.isContrastIncreased, displayScale: displayScale)
    }
}
