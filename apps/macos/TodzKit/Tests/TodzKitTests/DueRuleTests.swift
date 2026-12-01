import Foundation
import Testing
@testable import TodzKit

private let today = CalendarDate(year: 2026, month: 12, day: 1)
private let yesterday = CalendarDate(year: 2026, month: 11, day: 30)
private let tomorrow = CalendarDate(year: 2026, month: 12, day: 2)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let saoPaulo = TimeZone(identifier: harnessTimeZoneIdentifier)
private let aMinutePastHalfPastTwoInstant = Date(timeIntervalSince1970: 1_796_146_260)
private let halfPastTwoSharpInstant = Date(timeIntervalSince1970: 1_796_146_200)

private func isOverdue(dueDate: CalendarDate?, dueTime: WallTime?, wallTime: WallTime) -> Bool {
    DueRule.isOverdue(dueDate: dueDate, dueTime: dueTime, today: today, wallTime: wallTime)
}

@Suite struct DueRuleTests {
    @Test(arguments: [WallTime(hour: 0, minute: 0), WallTime(hour: 23, minute: 59)])
    func anUntimedTaskDueTodayIsNeverOverdue(wallTime: WallTime) {
        #expect(!isOverdue(dueDate: today, dueTime: nil, wallTime: wallTime))
    }

    @Test func aTaskWithoutADueDateIsNeverOverdue() {
        #expect(!isOverdue(dueDate: nil, dueTime: nil, wallTime: halfPastTwo))
    }

    @Test func aTaskDueBeforeTodayIsOverdueWhateverItsTime() {
        #expect(isOverdue(dueDate: yesterday, dueTime: nil, wallTime: halfPastTwo))
        #expect(isOverdue(dueDate: yesterday, dueTime: WallTime(hour: 23, minute: 59), wallTime: WallTime(hour: 0, minute: 0)))
    }

    @Test func aTaskDueTomorrowIsNeverOverdueEvenWithAnEarlierTime() {
        #expect(!isOverdue(dueDate: tomorrow, dueTime: WallTime(hour: 0, minute: 0), wallTime: WallTime(hour: 23, minute: 59)))
    }

    @Test func aTimedTaskDueTodayIsOverdueOnceItsMinuteHasPassed() {
        #expect(isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: WallTime(hour: 14, minute: 31)))
        #expect(isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: WallTime(hour: 15, minute: 0)))
    }

    @Test func aTimedTaskDueTodayIsNotOverdueDuringItsOwnMinuteOrBefore() {
        #expect(!isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: halfPastTwo))
        #expect(!isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: WallTime(hour: 9, minute: 0)))
    }

    @Test func theWallTimeOfAnInstantDecidesInTheAppsTimeZone() throws {
        let zone = try #require(saoPaulo)
        let atTheMinute = WallTime.now(in: zone, at: halfPastTwoSharpInstant)
        let aMinuteLater = WallTime.now(in: zone, at: aMinutePastHalfPastTwoInstant)
        #expect(!isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: atTheMinute))
        #expect(isOverdue(dueDate: today, dueTime: halfPastTwo, wallTime: aMinuteLater))
    }
}
