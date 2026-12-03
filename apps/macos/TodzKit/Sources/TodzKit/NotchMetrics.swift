import CoreGraphics

private let peekSideExtension: CGFloat = 80
private let peekExtraHeight: CGFloat = 32
private let expandedWidth: CGFloat = 440
private let expandedContentMaximumHeight: CGFloat = 560
private let expandedContentVisibleShare: CGFloat = 0.6
private let halfDivisor: CGFloat = 2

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

extension NotchFrames {
    public func hugging(contentHeight: CGFloat) -> NotchFrames {
        let height = min(expanded.height, collapsed.height + max(contentHeight, 0))
        let hugged = CGRect(x: expanded.minX, y: expanded.maxY - height, width: expanded.width, height: height)
        return NotchFrames(collapsed: collapsed, peek: peek, expanded: hugged)
    }
}

public enum NotchMetrics {
    public static func notchScreen(among screens: [NotchScreen]) -> NotchScreen? {
        screens.first { frames(for: $0) != nil }
    }

    public static let earExtension: CGFloat = 36
    public static let earRingDiameter: CGFloat = 18
    public static let earRingLineWidth: CGFloat = 2.5

    public static func frames(for screen: NotchScreen, showsEars: Bool) -> NotchFrames? {
        guard let plain = frames(for: screen) else { return nil }
        guard showsEars, let extent = earExtent(of: screen) else { return plain }
        let collapsed = plain.collapsed.insetBy(dx: -extent, dy: 0)
        return NotchFrames(collapsed: collapsed, peek: plain.peek, expanded: plain.expanded)
    }

    public static func ears(in screen: NotchScreen, isRightToLeft: Bool) -> NotchEars? {
        guard let extent = earExtent(of: screen), let plain = frames(for: screen) else { return nil }
        let bodyWidth = extent - radii(of: .collapsed).ear
        let height = plain.collapsed.height
        let leadingSlot = CGRect(x: radii(of: .collapsed).ear, y: 0, width: bodyWidth, height: height)
        let trailingSlot = CGRect(x: plain.collapsed.width + 2 * extent - radii(of: .collapsed).ear - bodyWidth, y: 0, width: bodyWidth, height: height)
        guard isRightToLeft else { return NotchEars(ring: leadingSlot, count: trailingSlot) }
        return NotchEars(ring: trailingSlot, count: leadingSlot)
    }

    private static func earExtent(of screen: NotchScreen) -> CGFloat? {
        guard let leftWidth = screen.auxiliaryTopLeftWidth, let rightWidth = screen.auxiliaryTopRightWidth else { return nil }
        return min(earExtension, leftWidth, rightWidth)
    }

    public static func frames(for screen: NotchScreen) -> NotchFrames? {
        guard screen.safeAreaTop > 0, let leftWidth = screen.auxiliaryTopLeftWidth, let rightWidth = screen.auxiliaryTopRightWidth else { return nil }
        let notchWidth = screen.frame.width - leftWidth - rightWidth
        let centerX = screen.frame.minX + leftWidth + notchWidth / halfDivisor
        let expandedHeight = screen.safeAreaTop + min(expandedContentMaximumHeight, expandedContentVisibleShare * screen.visibleFrame.height)
        return NotchFrames(
            collapsed: flushWithTop(of: screen, centerX: centerX, width: notchWidth, height: screen.safeAreaTop),
            peek: flushWithTop(of: screen, centerX: centerX, width: notchWidth + 2 * peekSideExtension, height: screen.safeAreaTop + peekExtraHeight),
            expanded: flushWithTop(of: screen, centerX: centerX, width: expandedWidth, height: expandedHeight)
        )
    }

    public static func radii(of stage: NotchStage) -> NotchRadii {
        switch stage {
        case .collapsed: NotchRadii(ear: 6, bottom: 8)
        case .peek: NotchRadii(ear: 16, bottom: 16)
        case .expanded: NotchRadii(ear: 20, bottom: 28)
        }
    }

    private static func flushWithTop(of screen: NotchScreen, centerX: CGFloat, width: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: centerX - width / halfDivisor, y: screen.frame.maxY - height, width: width, height: height)
    }
}
