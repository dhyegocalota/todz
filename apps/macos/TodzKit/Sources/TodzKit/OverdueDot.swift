import AppKit

private let lightBar = NSColor(srgbRed: 255.0 / 255, green: 59.0 / 255, blue: 48.0 / 255, alpha: 1)
private let darkBar = NSColor(srgbRed: 255.0 / 255, green: 69.0 / 255, blue: 58.0 / 255, alpha: 1)
private let lightBarContrast = NSColor(srgbRed: 215.0 / 255, green: 0, blue: 21.0 / 255, alpha: 1)
private let darkBarContrast = NSColor(srgbRed: 255.0 / 255, green: 105.0 / 255, blue: 97.0 / 255, alpha: 1)

public enum OverdueDot {
    public static let diameter: CGFloat = 6
    public static let contrastDiameter: CGFloat = 7
    public static let ringWidth: CGFloat = 1
    public static let gap: CGFloat = 1.5

    // NB ADR 0147: system red pinned as sRGB tokens, darker under Increase Contrast on a light bar and lighter on a dark one.
    public static func color(isDark: Bool, isContrastIncreased: Bool) -> NSColor {
        switch (isDark, isContrastIncreased) {
        case (false, false): lightBar
        case (true, false): darkBar
        case (false, true): lightBarContrast
        case (true, true): darkBarContrast
        }
    }

    public static func frame(besideContentOf size: CGSize, isContrastIncreased: Bool) -> CGRect {
        let side = isContrastIncreased ? contrastDiameter : diameter
        return CGRect(x: size.width + gap, y: size.height - side, width: side, height: side)
    }
}
