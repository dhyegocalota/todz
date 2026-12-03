import AppKit

public enum OverdueDot {
    public static let diameter: CGFloat = 6
    public static let contrastDiameter: CGFloat = 7
    public static let ringWidth: CGFloat = 1
    public static let gap: CGFloat = 1.5

    public static func color(isDark: Bool, isContrastIncreased: Bool) -> NSColor {
        .clear
    }

    public static func frame(besideContentOf size: CGSize, isContrastIncreased: Bool) -> CGRect {
        .zero
    }
}
