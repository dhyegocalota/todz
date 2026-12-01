import Foundation

public enum MenuBarLayout {
    public static let glyphTrailingInset = 2.5
    public static let countGap = 1.5
    public static let countRise = 0.5
    public static let ribbonPillHeight = 18.0
    public static let ribbonPillInset = 6.0
    public static let countPillInset = 3.0
    public static let increasedContrastDarkening = 0.2

    public static var glyphSpacing: Double {
        countGap - glyphTrailingInset
    }

    public static func textOrigin(glyphWidth: Double) -> Double {
        glyphWidth + glyphSpacing
    }

    public static func ribbonPillWidth(textOrigin: Double, revealedWidth: Double) -> Double {
        textOrigin + revealedWidth + 2 * ribbonPillInset
    }
}
