import Foundation

private let channelMaximum = 255.0
private let hexFormat = "#%02X%02X%02X"

public struct NoteAccent: Equatable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    public var cssValue: String {
        String(format: hexFormat, Self.channel(red), Self.channel(green), Self.channel(blue))
    }

    private static func channel(_ component: Double) -> Int {
        Int((min(max(component, .zero), 1) * channelMaximum).rounded())
    }
}
