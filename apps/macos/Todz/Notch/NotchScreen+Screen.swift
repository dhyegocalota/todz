import AppKit
import CoreGraphics
import TodzKit

private let flatLayer = 0
private let boundsKey = kCGWindowBounds as String
private let layerKey = kCGWindowLayer as String

extension NotchScreen {
    @MainActor init(screen: NSScreen) {
        self.init(
            frame: screen.frame,
            visibleFrame: screen.visibleFrame,
            safeAreaTop: screen.safeAreaInsets.top,
            auxiliaryTopLeftWidth: screen.auxiliaryTopLeftArea?.width,
            auxiliaryTopRightWidth: screen.auxiliaryTopRightArea?.width
        )
    }
}

enum NotchWindowFrames {
    @MainActor static func onScreen() -> [CGRect] {
        guard let primaryHeight = NSScreen.screens.first?.frame.height else { return [] }
        guard let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else { return [] }
        return windows.compactMap { frame(of: $0, primaryHeight: primaryHeight) }
    }

    private static func frame(of window: [String: Any], primaryHeight: CGFloat) -> CGRect? {
        guard window[layerKey] as? Int == flatLayer else { return nil }
        guard let bounds = window[boundsKey] as? NSDictionary, let rect = CGRect(dictionaryRepresentation: bounds) else { return nil }
        return CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
    }
}
