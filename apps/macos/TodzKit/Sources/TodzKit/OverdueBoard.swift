import Foundation

public struct OverdueBoard: Equatable, Sendable {
    public init(open: [BoardTask], today: CalendarDate, wallTime: WallTime, timeZone: TimeZone) {}

    public var overdueCount: Int {
        0
    }

    public var crossings: [OverdueCrossing] {
        []
    }

    public func nextCrossing(after instant: Date) -> Date? {
        nil
    }

    public func due(at instant: Date, excluding announced: Set<String>) -> [OverdueCrossing] {
        []
    }

    public func stillOverdue(_ keys: Set<OverdueKey>) -> [OverdueCrossing] {
        []
    }
}
