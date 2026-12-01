import CoreGraphics

public enum NotchVisibility {
    public static func isFullScreen(screen: NotchScreen, windowFrames: [CGRect]) -> Bool {
        false
    }

    public static func isShown(isOn: Bool, screen: NotchScreen?, windowFrames: [CGRect]) -> Bool {
        false
    }
}
