import CoreGraphics

public enum NotchStage: CaseIterable, Sendable {
    case collapsed
    case peek
    case expanded
}

public struct NotchFrames: Equatable, Sendable {
    public let collapsed: CGRect
    public let peek: CGRect
    public let expanded: CGRect

    public func frame(of stage: NotchStage) -> CGRect {
        switch stage {
        case .collapsed: collapsed
        case .peek: peek
        case .expanded: expanded
        }
    }
}

public struct NotchRadii: Equatable, Sendable {
    public let ear: CGFloat
    public let bottom: CGFloat
}

public enum NotchMetrics {
    public static func notchScreen(among screens: [NotchScreen]) -> NotchScreen? {
        nil
    }

    public static func frames(for screen: NotchScreen) -> NotchFrames? {
        nil
    }

    public static func radii(of stage: NotchStage) -> NotchRadii {
        NotchRadii(ear: 0, bottom: 0)
    }
}
