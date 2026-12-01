import Foundation
import Testing
@testable import TodzKit

private let saoPaulo = "America/Sao_Paulo"
private let newYork = "America/New_York"
private let berlin = "Europe/Berlin"
private let tokyo = "Asia/Tokyo"
private let dueDay = ReminderFixtures.dueDay
private let halfPastTwo = ReminderFixtures.halfPastTwo
private let halfPastTwoAtNight = WallTime(hour: 2, minute: 30)

private struct Expected: Sendable {
    let preset: ReminderPreset
    let day: Int
    let hour: Int
    let minute: Int
}

private let timedExpectations = [
    Expected(preset: .atTime, day: 4, hour: 14, minute: 30),
    Expected(preset: .fiveMinutesBefore, day: 4, hour: 14, minute: 25),
    Expected(preset: .tenMinutesBefore, day: 4, hour: 14, minute: 20),
    Expected(preset: .fifteenMinutesBefore, day: 4, hour: 14, minute: 15),
    Expected(preset: .thirtyMinutesBefore, day: 4, hour: 14, minute: 0),
    Expected(preset: .oneHourBefore, day: 4, hour: 13, minute: 30),
    Expected(preset: .twoHoursBefore, day: 4, hour: 12, minute: 30),
    Expected(preset: .oneDayBefore, day: 3, hour: 14, minute: 30),
    Expected(preset: .twoDaysBefore, day: 2, hour: 14, minute: 30),
]

private let allDayExpectations = [
    Expected(preset: .onTheDayAtNine, day: 4, hour: 9, minute: 0),
    Expected(preset: .oneDayBeforeAtNine, day: 3, hour: 9, minute: 0),
    Expected(preset: .twoDaysBeforeAtNine, day: 2, hour: 9, minute: 0),
]

private func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) throws -> Date {
    try ReminderFixtures.instant(year, month, day, hour, minute, in: .gmt)
}

@Suite struct ReminderMomentTests {
    @Test(arguments: timedExpectations)
    fileprivate func aTimedPresetFiresBeforeTheDueWallClockTime(expected: Expected) throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let moment = ReminderMoment.instant(preset: expected.preset, dueDate: dueDay, dueTime: halfPastTwo, timeZone: timeZone)
        #expect(moment == (try ReminderFixtures.instant(2026, 12, expected.day, expected.hour, expected.minute, in: timeZone)))
    }

    @Test(arguments: allDayExpectations)
    fileprivate func anAllDayPresetFiresAtNineLocal(expected: Expected) throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let moment = ReminderMoment.instant(preset: expected.preset, dueDate: dueDay, dueTime: nil, timeZone: timeZone)
        #expect(moment == (try ReminderFixtures.instant(2026, 12, expected.day, expected.hour, expected.minute, in: timeZone)))
    }

    @Test func oneWeekBeforeFiresAtNineSevenDaysEarlierAcrossTheMonth() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let moment = ReminderMoment.instant(preset: .oneWeekBeforeAtNine, dueDate: dueDay, dueTime: nil, timeZone: timeZone)
        #expect(moment == (try ReminderFixtures.instant(2026, 11, 27, 9, 0, in: timeZone)))
    }

    @Test(arguments: ReminderPreset.presets(of: .allDay))
    func anAllDayPresetOnATimedTaskHasNoMoment(preset: ReminderPreset) throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        #expect(ReminderMoment.instant(preset: preset, dueDate: dueDay, dueTime: halfPastTwo, timeZone: timeZone) == nil)
    }

    @Test(arguments: ReminderPreset.presets(of: .timed))
    func aTimedPresetOnAnUntimedTaskHasNoMoment(preset: ReminderPreset) throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        #expect(ReminderMoment.instant(preset: preset, dueDate: dueDay, dueTime: nil, timeZone: timeZone) == nil)
    }

    @Test func midnightIsTheStartOfTheDay() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let moment = ReminderMoment.instant(preset: .atTime, dueDate: dueDay, dueTime: WallTime(hour: 0, minute: 0), timeZone: timeZone)
        #expect(moment == dueDay.start(in: timeZone))
    }

    @Test func aDueTimeTheSpringForwardSkipsFiresAtTheNextTimeThatExists() throws {
        let timeZone = try ReminderFixtures.zone(newYork)
        let springDay = CalendarDate(year: 2026, month: 3, day: 8)
        #expect(ReminderMoment.instant(preset: .atTime, dueDate: springDay, dueTime: halfPastTwoAtNight, timeZone: timeZone) == (try utc(2026, 3, 8, 7, 30)))
        #expect(
            ReminderMoment.instant(preset: .fifteenMinutesBefore, dueDate: springDay, dueTime: halfPastTwoAtNight, timeZone: timeZone)
                == (try utc(2026, 3, 8, 7, 15))
        )
    }

    @Test func anHourBeforeAcrossTheSpringForwardIsAnElapsedHour() throws {
        let timeZone = try ReminderFixtures.zone(newYork)
        let springDay = CalendarDate(year: 2026, month: 3, day: 8)
        let moment = ReminderMoment.instant(preset: .oneHourBefore, dueDate: springDay, dueTime: WallTime(hour: 3, minute: 30), timeZone: timeZone)
        #expect(moment == (try utc(2026, 3, 8, 6, 30)))
    }

    @Test func aDayBeforeAcrossTheSpringForwardKeepsTheWallClockTime() throws {
        let timeZone = try ReminderFixtures.zone(newYork)
        let springDay = CalendarDate(year: 2026, month: 3, day: 8)
        let moment = ReminderMoment.instant(preset: .oneDayBefore, dueDate: springDay, dueTime: WallTime(hour: 9, minute: 0), timeZone: timeZone)
        #expect(moment == (try utc(2026, 3, 7, 14, 0)))
    }

    @Test func aDueTimeTheFallBackRepeatsFiresAtItsFirstOccurrence() throws {
        let timeZone = try ReminderFixtures.zone(berlin)
        let fallDay = CalendarDate(year: 2026, month: 10, day: 25)
        let moment = ReminderMoment.instant(preset: .atTime, dueDate: fallDay, dueTime: halfPastTwoAtNight, timeZone: timeZone)
        #expect(moment == (try utc(2026, 10, 25, 0, 30)))
    }

    @Test func theSameTaskFiresAtTheSameLocalTimeInEveryZone() throws {
        let inSaoPaulo = ReminderMoment.instant(preset: .atTime, dueDate: dueDay, dueTime: halfPastTwo, timeZone: try ReminderFixtures.zone(saoPaulo))
        let inTokyo = ReminderMoment.instant(preset: .atTime, dueDate: dueDay, dueTime: halfPastTwo, timeZone: try ReminderFixtures.zone(tokyo))
        #expect(inSaoPaulo == (try utc(2026, 12, 4, 17, 30)))
        #expect(inTokyo == (try utc(2026, 12, 4, 5, 30)))
    }

    @Test func theTriggerComponentsAreTheLocalWallClockWithoutAZone() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let components = ReminderMoment.triggerComponents(of: try ReminderFixtures.instant(2026, 12, 4, 14, 15, in: timeZone), timeZone: timeZone)
        #expect(components == DateComponents(year: 2026, month: 12, day: 4, hour: 14, minute: 15))
        #expect(components.timeZone == nil)
    }
}
