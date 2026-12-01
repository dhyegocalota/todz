public enum AddFlowStage: Equatable, Sendable {
    case preview
    case destination

    public static func first(titleCount: Int, choosesDestination: Bool) -> AddFlowStage? {
        guard titleCount > 1 else { return choosesDestination ? .destination : nil }
        return .preview
    }

    public func next(choosesDestination: Bool) -> AddFlowStage? {
        guard self == .preview, choosesDestination else { return nil }
        return .destination
    }
}
