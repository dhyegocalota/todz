public enum OverdueMoment: Equatable, Sendable {
    case task(RibbonTask)
    case batch(count: Int)

    public static func of(_ crossings: [OverdueCrossing]) -> OverdueMoment? {
        guard let first = crossings.first else { return nil }
        guard crossings.count > 1 else { return .task(first.task) }
        return .batch(count: crossings.count)
    }
}
