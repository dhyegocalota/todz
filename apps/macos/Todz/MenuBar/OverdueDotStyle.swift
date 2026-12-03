import AppKit
import SwiftUI

private let inkFailure = "the label color resolves in sRGB under both appearances"
private let appearanceFailure = "both bar appearances ship with the system"

struct OverdueDotStyle: Equatable {
    let ink: NSColor
    let isDarkBar: Bool
    let isContrastIncreased: Bool

    init(colorScheme: ColorScheme, isContrastIncreased: Bool) {
        let isDarkBar = colorScheme == .dark
        guard let appearance = NSAppearance(named: isDarkBar ? .darkAqua : .aqua) else { preconditionFailure(appearanceFailure) }
        var resolvedInk: NSColor?
        appearance.performAsCurrentDrawingAppearance { resolvedInk = NSColor.labelColor.usingColorSpace(.sRGB) }
        guard let resolvedInk else { preconditionFailure(inkFailure) }
        ink = resolvedInk
        self.isDarkBar = isDarkBar
        self.isContrastIncreased = isContrastIncreased
    }
}
