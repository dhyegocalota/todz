public enum OverdueMoment: Equatable, Sendable {
    case task(RibbonTask)
    case batch(count: Int)

    public static func of(_ crossings: [OverdueCrossing]) -> OverdueMoment? {
        nil
    }
}
