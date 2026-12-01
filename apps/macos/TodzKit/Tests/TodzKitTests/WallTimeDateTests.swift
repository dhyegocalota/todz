import Foundation
import Testing
@testable import TodzKit

private let dueDay = CalendarDate(year: 2026, month: 12, day: 4)
private let halfPastTwo = WallTime(hour: 14, minute: 30)

@Suite struct WallTimeDateTests {
    @Test(arguments: ["America/Sao_Paulo", "Asia/Tokyo", "Europe/Berlin"])
    func theInstantOfAWallTimeReadsBackAsTheSameWallTimeInThatZone(identifier: String) throws {
        let zone = try #require(TimeZone(identifier: identifier))
        let instant = halfPastTwo.date(on: dueDay, in: zone)
        #expect(WallTime.now(in: zone, at: instant) == halfPastTwo)
        #expect(CalendarDate.today(in: zone, at: instant) == dueDay)
    }

    @Test func theSameWallTimeIsADifferentInstantInAnotherZone() throws {
        let saoPaulo = try #require(TimeZone(identifier: "America/Sao_Paulo"))
        let tokyo = try #require(TimeZone(identifier: "Asia/Tokyo"))
        let hoursApart = halfPastTwo.date(on: dueDay, in: saoPaulo).timeIntervalSince(halfPastTwo.date(on: dueDay, in: tokyo)) / 3600
        #expect(hoursApart == 12)
    }
}
