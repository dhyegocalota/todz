import Foundation

private let overdueDelay: TimeInterval = 60

public enum WidgetTimelineMoments {
    public static func of(snapshot: WidgetSnapshot, after instant: Date, timeZone: TimeZone) -> [Date] {
        let moments = snapshot.open
            .filter { $0.dueDate == snapshot.day }
            .compactMap(\.dueTime)
            .map { $0.date(on: snapshot.day, in: timeZone).addingTimeInterval(overdueDelay) }
            .filter { $0 > instant }
        return Set(moments).sorted()
    }
}
