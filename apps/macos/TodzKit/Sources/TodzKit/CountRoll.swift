private let unreadableCount = "the menu bar badge text is a number or the capped text"

public enum CountRoll {
    // NB ADR 0142: a change in the count rolls the digit up or down with an accent pulse in timed frames on the status item, a burst coalesces into one roll, and Reduce Motion crossfades.
    public static let rise = 6.0
    public static let coalescingWindow = Duration.milliseconds(120)
    private static let noCountText = ""

    public static func frames(direction: CountDirection, isMotionReduced: Bool) -> [CountRollFrame] {
        let token = MotionRule.token(.bloom, isReduceMotionOn: isMotionReduced)
        let frameCount = token.durationMilliseconds * RibbonMotion.framesPerSecond / Int(millisecondsPerSecond)
        let isCrossfade = token == .crossfade
        let distance = isCrossfade ? 0 : (direction.countsDown ? -rise : rise)
        return (1...frameCount).map { index in
            let timeline = Double(index) / Double(frameCount)
            let progress = easedOut(timeline)
            return CountRollFrame(
                outgoingRise: distance * progress,
                outgoingOpacity: 1 - progress,
                incomingRise: -distance * (1 - progress),
                incomingOpacity: progress,
                pulse: isCrossfade ? 0 : envelope(timeline),
                duration: .seconds(1) / RibbonMotion.framesPerSecond
            )
        }
    }

    public static func isRolling(from previous: String?, to next: String?) -> Bool {
        guard previous != nil || next != nil else { return false }
        return previous != next
    }

    public static func text(of count: String?) -> String {
        guard let count else { return noCountText }
        return count
    }

    public static func direction(from previous: String?, to next: String?) -> CountDirection {
        CountDirection.of(from: value(of: previous), to: value(of: next))
    }

    private static func value(of count: String?) -> Int {
        guard let count else { return 0 }
        guard count != MenuBarBadge.cappedText else { return MenuBarBadge.cap + 1 }
        guard let value = Int(count) else { preconditionFailure(unreadableCount) }
        return value
    }

    private static func easedOut(_ progress: Double) -> Double {
        1 - (1 - progress) * (1 - progress)
    }

    private static func envelope(_ progress: Double) -> Double {
        4 * progress * (1 - progress)
    }
}
