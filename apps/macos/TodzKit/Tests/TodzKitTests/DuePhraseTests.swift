import Testing
@testable import TodzKit

private let today = CalendarDate(year: 2026, month: 12, day: 1)
private let yesterday = CalendarDate(year: 2026, month: 11, day: 30)
private let tomorrow = CalendarDate(year: 2026, month: 12, day: 2)
private let friday = CalendarDate(year: 2026, month: 12, day: 4)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let nineAM = WallTime(hour: 9, minute: 0)
private let midday = WallTime(hour: 12, minute: 0)

private func phrase(dueDate: CalendarDate, dueTime: WallTime?, wallTime: WallTime = midday, isDayShown: Bool = true) -> DuePhrase {
    DuePhrase(dueDate: dueDate, dueTime: dueTime, today: today, wallTime: wallTime, isDayShown: isDayShown)
}

@Suite struct DuePhraseTests {
    @Test func todayWithATimeSaysTodayAndTheTime() {
        let due = phrase(dueDate: today, dueTime: halfPastTwo)
        #expect(due.day == .today)
        #expect(due.time == halfPastTwo)
        #expect(!due.isOverdue)
    }

    @Test func tomorrowWithATimeSaysTomorrowAndTheTime() {
        let due = phrase(dueDate: tomorrow, dueTime: nineAM)
        #expect(due.day == .tomorrow)
        #expect(due.time == nineAM)
    }

    @Test func aLaterDayNamesTheDate() {
        #expect(phrase(dueDate: friday, dueTime: halfPastTwo).day == .other(friday))
    }

    @Test func anUntimedTaskKeepsTheDayAlone() {
        let due = phrase(dueDate: today, dueTime: nil)
        #expect(due.day == .today)
        #expect(due.time == nil)
        #expect(!due.isOverdue)
    }

    @Test func aPastDayIsOverdueWithOrWithoutATime() {
        #expect(phrase(dueDate: yesterday, dueTime: nil).isOverdue)
        #expect(phrase(dueDate: yesterday, dueTime: halfPastTwo).isOverdue)
        #expect(phrase(dueDate: yesterday, dueTime: nil).day == .other(yesterday))
    }

    @Test func aTimeEarlierThanNowTodayIsOverdue() {
        #expect(phrase(dueDate: today, dueTime: nineAM, wallTime: halfPastTwo).isOverdue)
        #expect(!phrase(dueDate: today, dueTime: halfPastTwo, wallTime: nineAM).isOverdue)
    }

    @Test func aViewThatSaysTheDayLeavesOnlyTheTime() {
        let due = phrase(dueDate: today, dueTime: halfPastTwo, isDayShown: false)
        #expect(due.day == nil)
        #expect(due.time == halfPastTwo)
    }

    @Test func itKeepsTodayToFormatDatesWithoutTheYear() {
        #expect(phrase(dueDate: friday, dueTime: nil).today == today)
    }
}
