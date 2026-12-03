import CoreGraphics

public struct NotchEars: Equatable, Sendable {
    public let ring: CGRect
    public let count: CGRect

    public init(ring: CGRect, count: CGRect) {
        self.ring = ring
        self.count = count
    }
}
