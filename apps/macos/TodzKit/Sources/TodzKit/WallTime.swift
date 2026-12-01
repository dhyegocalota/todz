import Foundation

private let textFormat = "%02d:%02d"
private let notATimeDescription = "a due time is not a wall-clock time"

public struct WallTime: Codable, Sendable, Hashable, Comparable {
    public let hour: Int
    public let minute: Int

    public static func < (lhs: WallTime, rhs: WallTime) -> Bool {
        [lhs.hour, lhs.minute].lexicographicallyPrecedes([rhs.hour, rhs.minute])
    }

    public static func now(in timeZone: TimeZone, at instant: Date) -> WallTime {
        let calendar = gregorianCalendar(in: timeZone)
        return WallTime(hour: calendar.component(.hour, from: instant), minute: calendar.component(.minute, from: instant))
    }

    public init(hour: Int, minute: Int) {
        self.hour = hour
        self.minute = minute
    }

    public init?(text: String) {
        guard let match = text.wholeMatch(of: /([01][0-9]|2[0-3]):([0-5][0-9])/) else { return nil }
        guard let hour = Int(match.1), let minute = Int(match.2) else { return nil }
        self.init(hour: hour, minute: minute)
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let time = WallTime(text: text) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: notATimeDescription)
        }
        self = time
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(text)
    }

    public var text: String {
        String(format: textFormat, hour, minute)
    }
}
