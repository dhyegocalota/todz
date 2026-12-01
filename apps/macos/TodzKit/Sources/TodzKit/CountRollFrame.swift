public struct CountRollFrame: Equatable, Sendable {
    public let outgoingRise: Double
    public let outgoingOpacity: Double
    public let incomingRise: Double
    public let incomingOpacity: Double
    public let pulse: Double
    public let duration: Duration

    public static let holding = CountRollFrame(outgoingRise: 0, outgoingOpacity: 1, incomingRise: 0, incomingOpacity: 0, pulse: 0, duration: .zero)

    public init(outgoingRise: Double, outgoingOpacity: Double, incomingRise: Double, incomingOpacity: Double, pulse: Double, duration: Duration) {
        self.outgoingRise = outgoingRise
        self.outgoingOpacity = outgoingOpacity
        self.incomingRise = incomingRise
        self.incomingOpacity = incomingOpacity
        self.pulse = pulse
        self.duration = duration
    }
}
