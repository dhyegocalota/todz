import Testing
@testable import TodzKit

private let tuesdayTheFirst = CalendarDate(year: 2026, month: 12, day: 1)

@Suite struct RecurrenceChoiceTests {
    @Test func everyRecurrenceBelongsToItsChoice() {
        #expect(RecurrenceChoice(nil) == .never)
        #expect(RecurrenceChoice(.daily) == .daily)
        #expect(RecurrenceChoice(.weekdays) == .weekdays)
        #expect(RecurrenceChoice(.weekly(days: [.monday])) == .weekly)
        #expect(RecurrenceChoice(.monthly(day: 5)) == .monthly)
        #expect(RecurrenceChoice(.everyNDays(interval: 4)) == .everyNDays)
    }

    @Test func aChoiceStartsFromTheReferenceDate() {
        #expect(RecurrenceChoice.never.recurrence(referenceDate: tuesdayTheFirst) == nil)
        #expect(RecurrenceChoice.daily.recurrence(referenceDate: tuesdayTheFirst) == .daily)
        #expect(RecurrenceChoice.weekdays.recurrence(referenceDate: tuesdayTheFirst) == .weekdays)
        #expect(RecurrenceChoice.weekly.recurrence(referenceDate: tuesdayTheFirst) == .weekly(days: [.tuesday]))
        #expect(RecurrenceChoice.monthly.recurrence(referenceDate: tuesdayTheFirst) == .monthly(day: 1))
        #expect(RecurrenceChoice.everyNDays.recurrence(referenceDate: tuesdayTheFirst) == .everyNDays(interval: RecurrenceChoice.defaultInterval))
    }

    @Test func everyChoiceStartsValid() {
        let starts = RecurrenceChoice.allCases.compactMap { $0.recurrence(referenceDate: tuesdayTheFirst) }
        let invalid = starts.filter { !$0.isValid }
        #expect(invalid.isEmpty)
    }

    @Test func aWeeklyRecurrenceTogglesDaysAndKeepsMondayFirst() {
        let toggled = TaskRecurrence.weekly(days: [.tuesday]).togglingDay(.sunday).togglingDay(.monday)
        #expect(toggled == .weekly(days: [.monday, .tuesday, .sunday]))
        #expect(toggled.togglingDay(.tuesday) == .weekly(days: [.monday, .sunday]))
    }

    @Test func theLastDayCannotBeToggledOff() {
        #expect(TaskRecurrence.weekly(days: [.friday]).togglingDay(.friday) == .weekly(days: [.friday]))
    }

    @Test func otherKindsIgnoreAToggle() {
        #expect(TaskRecurrence.daily.togglingDay(.monday) == .daily)
        #expect(TaskRecurrence.monthly(day: 3).togglingDay(.monday) == .monthly(day: 3))
    }
}
