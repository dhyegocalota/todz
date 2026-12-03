import AppKit
import SwiftUI
import TodzKit

enum NotchLayout {
    // NB ADR 0140: the panel floats three levels above the menu bar so it covers the notch row.
    static let panelLevel = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
    static let contentWidth = ComfortMetrics.Popover.width
    static let shadowBleed: CGFloat = 32
    static let shadowOpacity = 0.35
    static let shadowRadius: CGFloat = 24
    static let shadowOffset: CGFloat = 8
    static let contrastStrokeOpacity = 0.25
    static let contrastStrokeWidth: CGFloat = 1
    static let ringTrackOpacity = 0.25
    static let ringTrackContrastOpacity = 0.45
    static let peekEarInset: CGFloat = 12
    static let peekTargetSize: CGFloat = 28
    static let peekEarSpacing: CGFloat = 6
    static let peekHorizontalPadding: CGFloat = 12

    static func ringTrack(isContrastIncreased: Bool) -> AnyShapeStyle {
        AnyShapeStyle(Color.white.opacity(isContrastIncreased ? ringTrackContrastOpacity : ringTrackOpacity))
    }

    static func panelFrame(of stage: NotchStage, in frames: NotchFrames) -> CGRect {
        let frame = frames.frame(of: stage)
        guard stage == .expanded else { return frame }
        return CGRect(x: frame.minX - shadowBleed, y: frame.minY - shadowBleed, width: frame.width + 2 * shadowBleed, height: frame.height + shadowBleed)
    }
}
