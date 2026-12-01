public enum NotchTimer: Equatable, Sendable {
    case hoverIntent
    case peekDwell
    case exitGrace

    public var delayMilliseconds: Int {
        0
    }
}

public enum NotchTimerPlan: Equatable, Sendable {
    case keep
    case cancel
    case start(NotchTimer)
}

public enum NotchEvent: Equatable, Sendable {
    case pointerEntered
    case pointerExited
    case timerElapsed(NotchTimer)
    case clickedInside
    case clickedOutside
    case escapePressed
    case closeRequested
    case inputHoldChanged(isHeld: Bool)
    case hidden
}

public struct NotchPresence: Equatable, Sendable {
    public private(set) var stage = NotchStage.collapsed
    public private(set) var isKey = false
    public private(set) var isPointerInside = false
    public private(set) var isInputHeld = false

    public init() {}

    public mutating func apply(_ event: NotchEvent) -> NotchTimerPlan {
        .keep
    }
}
