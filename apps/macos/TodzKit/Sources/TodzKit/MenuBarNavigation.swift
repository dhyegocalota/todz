public enum MenuBarFocus: Hashable, Sendable {
    case composer
    case row(TaskKey)
    case openTitle(TaskKey)
    case doneToday
    case weekAhead
    case weekShowAll

    public var focusedTask: TaskKey? {
        switch self {
        case let .row(key), let .openTitle(key): key
        case .composer, .doneToday, .weekAhead, .weekShowAll: nil
        }
    }
}

public enum MenuBarDirection: Sendable {
    case up
    case down
}

public enum MenuBarNavigation {
    public static func targets(
        hasComposer: Bool,
        rows: [TaskKey],
        hasDoneToday: Bool,
        doneRows: [TaskKey],
        hasWeekAhead: Bool = false,
        weekRows: [TaskKey] = [],
        hasWeekShowAll: Bool = false
    ) -> [MenuBarFocus] {
        let composer: [MenuBarFocus] = hasComposer ? [.composer] : []
        let done: [MenuBarFocus] = hasDoneToday ? [.doneToday] : []
        let week: [MenuBarFocus] = hasWeekAhead ? [.weekAhead] : []
        let showAll: [MenuBarFocus] = hasWeekShowAll ? [.weekShowAll] : []
        return composer + rows.map { MenuBarFocus.row($0) } + done + doneRows.map { MenuBarFocus.row($0) } + week + weekRows.map { MenuBarFocus.row($0) } + showAll
    }

    public static func next(from current: MenuBarFocus?, direction: MenuBarDirection, in targets: [MenuBarFocus]) -> MenuBarFocus? {
        guard let first = targets.first else { return nil }
        guard let current, let index = targets.firstIndex(of: current) else { return targets.contains(.composer) ? .composer : first }
        let step = direction == .down ? 1 : -1
        let stepped = min(max(index + step, targets.startIndex), targets.endIndex - 1)
        return targets[stepped]
    }
}
