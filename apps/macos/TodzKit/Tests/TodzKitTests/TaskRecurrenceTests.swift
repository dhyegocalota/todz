import Foundation
import Testing
@testable import TodzKit

private func wire(_ recurrence: TaskRecurrence) throws -> NSDictionary {
    let data = try OwnerCoding.encoder().encode(recurrence)
    return try #require(try JSONSerialization.jsonObject(with: data) as? NSDictionary)
}

private func decoded(_ json: String) throws -> TaskRecurrence {
    try OwnerCoding.decoder().decode(TaskRecurrence.self, from: Data(json.utf8))
}

@Suite struct TaskRecurrenceTests {
    @Test(arguments: [
        (TaskRecurrence.daily, "{\"kind\":\"daily\"}"),
        (TaskRecurrence.weekdays, "{\"kind\":\"weekdays\"}"),
        (TaskRecurrence.weekly(days: [.monday, .thursday]), "{\"kind\":\"weekly\",\"days\":[\"monday\",\"thursday\"]}"),
        (TaskRecurrence.monthly(day: 31), "{\"kind\":\"monthly\",\"day\":31}"),
        (TaskRecurrence.everyNDays(interval: 3), "{\"kind\":\"every_n_days\",\"interval\":3}"),
    ])
    func everyKindTravelsAsTheWireContractSays(recurrence: TaskRecurrence, json: String) throws {
        let expected = try #require(try JSONSerialization.jsonObject(with: Data(json.utf8)) as? NSDictionary)
        #expect(try wire(recurrence) == expected)
        #expect(try decoded(json) == recurrence)
    }

    @Test(arguments: [
        "{\"kind\":\"yearly\"}",
        "{\"kind\":\"weekly\",\"days\":[\"funday\"]}",
        "{\"kind\":\"weekly\"}",
        "{\"kind\":\"monthly\"}",
        "{\"kind\":\"every_n_days\"}",
        "{}",
    ])
    func aShapeTheContractDoesNotKnowIsRefused(json: String) {
        #expect(throws: DecodingError.self) { try decoded(json) }
    }

    @Test func chosenDaysAreDistinctAndMondayFirst() {
        #expect(TaskRecurrence.weekly(on: [.sunday, .thursday, .monday]) == .weekly(days: [.monday, .thursday, .sunday]))
    }

    @Test func theRangesTheServerChecksAreChecked() {
        #expect(TaskRecurrence.daily.isValid)
        #expect(TaskRecurrence.weekdays.isValid)
        #expect(TaskRecurrence.weekly(days: [.friday]).isValid)
        #expect(!TaskRecurrence.weekly(days: []).isValid)
        #expect(TaskRecurrence.monthly(day: 1).isValid)
        #expect(TaskRecurrence.monthly(day: 31).isValid)
        #expect(!TaskRecurrence.monthly(day: 0).isValid)
        #expect(!TaskRecurrence.monthly(day: 32).isValid)
        #expect(TaskRecurrence.everyNDays(interval: 1).isValid)
        #expect(TaskRecurrence.everyNDays(interval: 365).isValid)
        #expect(!TaskRecurrence.everyNDays(interval: 0).isValid)
        #expect(!TaskRecurrence.everyNDays(interval: 366).isValid)
    }

    @Test func aDateKnowsItsWeekday() {
        #expect(CalendarDate(year: 2026, month: 12, day: 1).weekday == .tuesday)
        #expect(CalendarDate(year: 2026, month: 12, day: 6).weekday == .sunday)
        #expect(CalendarDate(year: 2026, month: 12, day: 7).weekday == .monday)
    }

    @Test func thePresetsFollowTheDateTheyAreGiven() {
        let date = CalendarDate(year: 2026, month: 12, day: 31)
        #expect(TaskRecurrence.weekly(onDayOf: date) == .weekly(days: [.thursday]))
        #expect(TaskRecurrence.monthly(onDayOf: date) == .monthly(day: 31))
    }

    @Test func aTaskWithoutTheFieldIsNotRecurring() throws {
        let task = try OwnerFixtures.decoded(TaskRecord.self, from: OwnerFixtures.openTaskJSON(number: 1))
        #expect(task.recurrence == nil)
    }

    @Test func aTaskCarriesItsRecurrenceBothWays() throws {
        let json = OwnerFixtures.recurringTaskJSON(number: 1, recurrenceJSON: "{\"kind\":\"weekly\",\"days\":[\"tuesday\"]}")
        let task = try OwnerFixtures.decoded(TaskRecord.self, from: json)
        #expect(task.recurrence == .weekly(days: [.tuesday]))
        let again = try OwnerCoding.decoder().decode(TaskRecord.self, from: OwnerCoding.encoder().encode(task))
        #expect(again == task)
    }

    @Test func aTaskWithANullRecurrenceIsNotRecurring() throws {
        let json = OwnerFixtures.recurringTaskJSON(number: 1, recurrenceJSON: "null")
        #expect(try OwnerFixtures.decoded(TaskRecord.self, from: json).recurrence == nil)
    }

    @Test func aHistoryLineCanNameTheRecurrenceField() throws {
        let json = "{\"at\":1,\"actor\":\(OwnerFixtures.ownerActorJSON),\"action\":\"updated\",\"fields\":[\"recurrence\"],\"note\":null}"
        #expect(try OwnerFixtures.decoded(HistoryEntry.self, from: json).fields == [.recurrence])
    }

    @Test func aCompletionCarriesTheNextOccurrence() throws {
        let next = OwnerFixtures.recurringTaskJSON(number: 9, recurrenceJSON: "{\"kind\":\"daily\"}")
        let json = "{\"task\":\(OwnerFixtures.openTaskJSON(number: 8, state: "done")),\"already_done\":false,\"next_occurrence\":\(next)}"
        let completed = try OwnerFixtures.decoded(CompletedTask.self, from: json)
        #expect(completed.nextOccurrence?.number == 9)
        #expect(completed.nextOccurrence?.recurrence == .daily)
    }

    @Test func aCompletionWithoutAnOccurrenceHasNone() throws {
        let json = "{\"task\":\(OwnerFixtures.openTaskJSON(number: 8, state: "done")),\"already_done\":false,\"next_occurrence\":null}"
        #expect(try OwnerFixtures.decoded(CompletedTask.self, from: json).nextOccurrence == nil)
    }
}
