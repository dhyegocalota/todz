import Foundation

public enum WidgetTimelineMoments {
    public static func of(snapshot: WidgetSnapshot, after instant: Date, timeZone: TimeZone) -> [Date] {
        let moments = snapshot.open
            .filter { $0.dueDate == snapshot.day }
            .compactMap(\.dueTime)
            .map { OverdueInstant.of(day: snapshot.day, time: $0, timeZone: timeZone) }
            .filter { $0 > instant }
        return Set(moments).sorted()
    }
}
