import Foundation

public struct OverdueCrossing: Equatable, Sendable {
    public let key: OverdueKey
    public let task: RibbonTask
    public let crossesAt: Date

    public init(key: OverdueKey, task: RibbonTask, crossesAt: Date) {
        self.key = key
        self.task = task
        self.crossesAt = crossesAt
    }
}
