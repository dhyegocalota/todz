import Testing
@testable import TodzKit

private let wednesday = CalendarDate(year: 2026, month: 12, day: 9)
private let monday = CalendarDate(year: 2026, month: 12, day: 7)
private let sunday = CalendarDate(year: 2026, month: 12, day: 13)
private let thursday = CalendarDate(year: 2026, month: 12, day: 10)
private let halfPastTwo = WallTime(hour: 14, minute: 30)

@Suite struct DueDateChoiceTests {
    @Test func theChoicesAreTodayTomorrowTomorrowMorningAndNextWeekInThatOrder() {
        #expect(DueDateChoice.allCases == [.today, .tomorrow, .tomorrowMorning, .nextWeek])
    }

    @Test func tomorrowMorningIsTomorrowAtTheDefaultTime() {
        #expect(DueDateChoice.tomorrowMorning.dueDate(today: wednesday) == DueDateChoice.tomorrow.dueDate(today: wednesday))
        #expect(DueDateChoice.tomorrowMorning.dueTime == DueTimeChoices.defaultTime)
    }

    @Test func theOtherChoicesKeepTheTaskTime() {
        #expect([DueDateChoice.today, .tomorrow, .nextWeek].allSatisfy { $0.dueTime == nil })
        #expect(DueDateChoice.tomorrow.dueTime(keeping: halfPastTwo) == halfPastTwo)
        #expect(DueDateChoice.nextWeek.dueTime(keeping: nil) == nil)
        #expect(DueDateChoice.tomorrowMorning.dueTime(keeping: halfPastTwo) == DueTimeChoices.defaultTime)
    }

    @Test func oneChoiceIsMarkedAndTheOneNamingTheTimeWins() {
        #expect(DueDateChoice.marked(dueDate: thursday, dueTime: DueTimeChoices.defaultTime, today: wednesday) == .tomorrowMorning)
        #expect(DueDateChoice.marked(dueDate: thursday, dueTime: halfPastTwo, today: wednesday) == .tomorrow)
        #expect(DueDateChoice.marked(dueDate: DueDateChoice.tomorrow.dueDate(today: sunday), dueTime: nil, today: sunday) == .tomorrow)
        #expect(DueDateChoice.marked(dueDate: nil, dueTime: nil, today: wednesday) == nil)
    }

    @Test func aChoiceIsCurrentWhenItWouldChangeNothing() {
        #expect(DueDateChoice.today.isCurrent(dueDate: wednesday, dueTime: halfPastTwo, today: wednesday))
        #expect(!DueDateChoice.today.isCurrent(dueDate: nil, dueTime: nil, today: wednesday))
        #expect(!DueDateChoice.tomorrowMorning.isCurrent(dueDate: thursday, dueTime: halfPastTwo, today: wednesday))
        #expect(DueDateChoice.tomorrowMorning.isCurrent(dueDate: thursday, dueTime: DueTimeChoices.defaultTime, today: wednesday))
    }

    @Test func fromAWednesdayTheyAreTodayThursdayAndTheComingMonday() {
        #expect(DueDateChoice.today.dueDate(today: wednesday) == wednesday)
        #expect(DueDateChoice.tomorrow.dueDate(today: wednesday) == CalendarDate(year: 2026, month: 12, day: 10))
        #expect(DueDateChoice.nextWeek.dueDate(today: wednesday) == CalendarDate(year: 2026, month: 12, day: 14))
    }

    @Test func fromAMondayNextWeekIsSevenDaysLater() {
        #expect(DueDateChoice.nextWeek.dueDate(today: monday) == CalendarDate(year: 2026, month: 12, day: 14))
    }

    @Test func fromASundayNextWeekIsTomorrow() {
        #expect(DueDateChoice.nextWeek.dueDate(today: sunday) == DueDateChoice.tomorrow.dueDate(today: sunday))
    }

    @Test func nextWeekIsAlwaysAMondayWithinSevenDays() {
        let days = (0..<14).map { wednesday.adding(days: $0) }
        #expect(days.allSatisfy { DueDateChoice.nextWeek.dueDate(today: $0).weekday == .monday })
        #expect(days.allSatisfy { (1...7).contains(DueDateChoice.nextWeek.dueDate(today: $0).days(since: $0)) })
    }

    @Test func theDatesCrossTheYearEndAndTheLeapDay() {
        let yearEnd = CalendarDate(year: 2026, month: 12, day: 31)
        let leapEve = CalendarDate(year: 2028, month: 2, day: 28)
        #expect(DueDateChoice.tomorrow.dueDate(today: yearEnd) == CalendarDate(year: 2027, month: 1, day: 1))
        #expect(DueDateChoice.nextWeek.dueDate(today: yearEnd) == CalendarDate(year: 2027, month: 1, day: 4))
        #expect(DueDateChoice.tomorrow.dueDate(today: leapEve) == CalendarDate(year: 2028, month: 2, day: 29))
        #expect(DueDateChoice.nextWeek.dueDate(today: leapEve) == CalendarDate(year: 2028, month: 3, day: 6))
    }

    @Test func aClockChangeWeekStaysInCalendarDays() {
        let beforeSpringForward = CalendarDate(year: 2027, month: 3, day: 12)
        let beforeFallBack = CalendarDate(year: 2026, month: 10, day: 31)
        #expect(DueDateChoice.nextWeek.dueDate(today: beforeSpringForward) == CalendarDate(year: 2027, month: 3, day: 15))
        #expect(DueDateChoice.tomorrow.dueDate(today: beforeFallBack) == CalendarDate(year: 2026, month: 11, day: 1))
        #expect(DueDateChoice.nextWeek.dueDate(today: beforeFallBack) == CalendarDate(year: 2026, month: 11, day: 2))
    }
}
