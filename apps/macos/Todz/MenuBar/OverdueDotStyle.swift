import AppKit

private let inkFailure = "the label color resolves in sRGB under both appearances"

struct OverdueDotStyle: Equatable {
    let ink: NSColor
    let isDarkBar: Bool
    let isContrastIncreased: Bool

    init(appearance: NSAppearance, isContrastIncreased: Bool) {
        var resolvedInk: NSColor?
        appearance.performAsCurrentDrawingAppearance { resolvedInk = NSColor.labelColor.usingColorSpace(.sRGB) }
        guard let resolvedInk else { preconditionFailure(inkFailure) }
        ink = resolvedInk
        isDarkBar = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        self.isContrastIncreased = isContrastIncreased
    }
}
