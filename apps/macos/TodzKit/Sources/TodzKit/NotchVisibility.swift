import CoreGraphics

public enum NotchVisibility {
    public static func isFullScreen(screen: NotchScreen, windowFrames: [CGRect]) -> Bool {
        windowFrames.contains(screen.frame)
    }

    public static func isShown(isOn: Bool, screen: NotchScreen?, windowFrames: [CGRect]) -> Bool {
        guard isOn, let screen else { return false }
        return !isFullScreen(screen: screen, windowFrames: windowFrames)
    }
}
