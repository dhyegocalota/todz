public enum NotchTimer: Equatable, Sendable {
    case hoverIntent
    case peekDwell
    case exitGrace
    case announceHold

    public var delayMilliseconds: Int {
        switch self {
        case .hoverIntent: 250
        case .peekDwell: 400
        case .exitGrace: 300
        case .announceHold: 4_000
        }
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
    case reminderArrived
    case announcementArrived
}

public struct NotchPresence: Equatable, Sendable {
    public private(set) var stage = NotchStage.collapsed
    public private(set) var isKey = false
    public private(set) var isPointerInside = false
    public private(set) var isInputHeld = false
    public private(set) var isAnnouncing = false

    public init() {}

    public mutating func apply(_ event: NotchEvent) -> NotchTimerPlan {
        switch event {
        case .pointerEntered: pointerEntered()
        case .pointerExited: pointerExited()
        case let .timerElapsed(timer): elapsed(timer)
        case .clickedInside: clickedInside()
        case .escapePressed: escapePressed()
        case .clickedOutside, .closeRequested: collapseWhenOpen()
        case let .inputHoldChanged(isHeld): inputHoldChanged(isHeld: isHeld)
        case .hidden: hidden()
        case .reminderArrived: reminderArrived()
        case .announcementArrived: .keep
        }
    }

    private var isOpen: Bool {
        stage != .collapsed
    }

    private mutating func pointerEntered() -> NotchTimerPlan {
        isPointerInside = true
        isAnnouncing = false
        switch stage {
        case .collapsed: return .start(.hoverIntent)
        case .peek: return .start(.peekDwell)
        case .expanded: return .cancel
        }
    }

    private mutating func pointerExited() -> NotchTimerPlan {
        isPointerInside = false
        switch stage {
        case .collapsed: return .cancel
        case .peek, .expanded: return isInputHeld ? .keep : .start(.exitGrace)
        }
    }

    private mutating func elapsed(_ timer: NotchTimer) -> NotchTimerPlan {
        switch timer {
        case .hoverIntent: return peekWhenResting()
        case .peekDwell: return expandWhenResting()
        case .exitGrace: return collapseWhenAbandoned()
        case .announceHold: return collapseWhenUntouched()
        }
    }

    private mutating func peekWhenResting() -> NotchTimerPlan {
        let isRestingOnTheNotch = stage == .collapsed && isPointerInside
        guard isRestingOnTheNotch else { return .keep }
        stage = .peek
        return .start(.peekDwell)
    }

    private mutating func expandWhenResting() -> NotchTimerPlan {
        let isRestingOnThePeek = stage == .peek && isPointerInside
        guard isRestingOnThePeek else { return .keep }
        stage = .expanded
        return .cancel
    }

    private mutating func collapseWhenAbandoned() -> NotchTimerPlan {
        let isAbandoned = isOpen && !isPointerInside && !isInputHeld
        guard isAbandoned else { return .keep }
        return collapse()
    }

    // NB ADR 0144: a reminder is the one time the notch opens by itself: a peek without focus that collapses after its hold.
    private mutating func reminderArrived() -> NotchTimerPlan {
        guard stage == .collapsed else { return .keep }
        stage = .peek
        isAnnouncing = true
        return .start(.announceHold)
    }

    private mutating func collapseWhenUntouched() -> NotchTimerPlan {
        guard isAnnouncing, stage == .peek else { return .keep }
        return collapse()
    }

    private mutating func clickedInside() -> NotchTimerPlan {
        isAnnouncing = false
        stage = .expanded
        isKey = true
        return .cancel
    }

    private mutating func escapePressed() -> NotchTimerPlan {
        guard isOpen, isKey else { return .keep }
        return collapse()
    }

    private mutating func collapseWhenOpen() -> NotchTimerPlan {
        guard isOpen else { return .keep }
        return collapse()
    }

    private mutating func inputHoldChanged(isHeld: Bool) -> NotchTimerPlan {
        guard isOpen else { return .keep }
        isInputHeld = isHeld
        let isReleasedWithPointerOut = !isHeld && !isPointerInside
        guard isReleasedWithPointerOut else { return .keep }
        return .start(.exitGrace)
    }

    private mutating func hidden() -> NotchTimerPlan {
        self = NotchPresence()
        return .cancel
    }

    private mutating func collapse() -> NotchTimerPlan {
        stage = .collapsed
        isKey = false
        isInputHeld = false
        isAnnouncing = false
        return .cancel
    }
}
