public enum AddFlowStage: Equatable, Sendable {
    case preview
    case destination

    public static func first(titleCount: Int, choosesDestination: Bool) -> AddFlowStage? {
        nil
    }

    public func next(choosesDestination: Bool) -> AddFlowStage? {
        nil
    }
}
