import Foundation
import Testing
@testable import TodzKit

private let inbox = Project(identifier: "inbox", name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let dueDay = CalendarDate(year: 2026, month: 12, day: 4)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let fourPM = WallTime(hour: 16, minute: 0)

private func encodedText(_ value: some Encodable) throws -> String {
    let encoder = OwnerCoding.encoder()
    encoder.outputFormatting = .sortedKeys
    return String(decoding: try encoder.encode(value), as: UTF8.self)
}

private func timedTaskJSON(dueTime: String, reminders: String) -> String {
    """
    {"number":1,"title":"Call the bank","notes":null,"due_date":"2026-12-04","due_time":\(dueTime),"reminders":\(reminders),\
    "state":"open","order_key":"a0","idempotency_key":null,"created_by":\(OwnerFixtures.ownerActorJSON),\
    "created_at":\(OwnerFixtures.createdAtMilliseconds),"updated_at":\(OwnerFixtures.updatedAtMilliseconds),"completed_at":null}
    """
}

private func applied(_ patch: TaskPatch, to task: MutableTask) -> TaskRecord? {
    var board = TaskBoard()
    board.merge(projectIdentifier: inbox.identifier, tasks: [task.record])
    let key = TaskKey(projectIdentifier: inbox.identifier, number: task.number)
    let outbox = Outbox().appending(.field(key, patch), isHeadSent: false)
    return board.applying(outbox).task(projectIdentifier: inbox.identifier, number: task.number)
}

private func timedTask() -> MutableTask {
    var task = MutableTask(number: 1, dueDate: dueDay)
    task.dueTime = halfPastTwo
    task.reminders = [.fifteenMinutesBefore, .oneDayBefore]
    return task
}

@Suite struct TaskDueTimeTests {
    @Test(arguments: [("14:30", 14, 30), ("00:00", 0, 0), ("23:59", 23, 59), ("09:05", 9, 5)])
    func aWallTimeReadsTwoDigitHoursAndMinutes(text: String, hour: Int, minute: Int) {
        #expect(WallTime(text: text) == WallTime(hour: hour, minute: minute))
        #expect(WallTime(text: text)?.text == text)
    }

    @Test(arguments: ["7:30", "24:00", "14:60", "14:30:00", "", "ab:cd"])
    func anythingElseIsNotAWallTime(text: String) {
        #expect(WallTime(text: text) == nil)
    }

    @Test func aTaskDecodesItsDueTimeAndReminders() throws {
        let json = timedTaskJSON(dueTime: #""14:30""#, reminders: #"["15_minutes_before","1_day_before"]"#)
        let task = try OwnerFixtures.decoded(TaskRecord.self, from: json)
        #expect(task.dueTime == halfPastTwo)
        #expect(task.reminders == [.fifteenMinutesBefore, .oneDayBefore])
    }

    @Test func aTaskFromAServerWithoutTimesHasNoTimeAndNoReminders() throws {
        let task = try OwnerFixtures.decoded(TaskRecord.self, from: OwnerFixtures.openTaskJSON(number: 1))
        #expect(task.dueTime == nil)
        #expect(task.reminders == [])
    }

    @Test func anUnknownPresetFailsTheDecode() {
        let json = timedTaskJSON(dueTime: #""14:30""#, reminders: #"["3_minutes_before"]"#)
        #expect(throws: DecodingError.self) { try OwnerFixtures.decoded(TaskRecord.self, from: json) }
    }

    @Test func aTimedTaskRoundTripsThroughTheCache() throws {
        let json = timedTaskJSON(dueTime: #""14:30""#, reminders: #"["at_time"]"#)
        let task = try OwnerFixtures.decoded(TaskRecord.self, from: json)
        let decoded = try OwnerCoding.decoder().decode(TaskRecord.self, from: OwnerCoding.encoder().encode(task))
        #expect(decoded == task)
    }

    @Test func theNewPatchesPinTheirJson() throws {
        #expect(try encodedText(TaskPatch.dueTime(halfPastTwo)) == #"{"due_time":"14:30"}"#)
        #expect(try encodedText(TaskPatch.dueTime(nil)) == #"{"due_time":null}"#)
        #expect(try encodedText(TaskPatch.reminders([.atTime, .oneHourBefore])) == #"{"reminders":["at_time","1_hour_before"]}"#)
        #expect(try encodedText(TaskPatch.reminders([])) == #"{"reminders":[]}"#)
    }

    @Test func theNewPatchesDecodeBackFromTheOutbox() throws {
        let patches: [TaskPatch] = [.dueTime(halfPastTwo), .dueTime(nil), .reminders([.onTheDayAtNine])]
        for patch in patches {
            let decoded = try OwnerCoding.decoder().decode(TaskPatch.self, from: OwnerCoding.encoder().encode(patch))
            #expect(decoded == patch)
        }
    }

    @Test func clearingTheDateClearsTheTimeAndTheReminders() throws {
        let task = try #require(applied(.dueDate(nil), to: timedTask()))
        #expect(task.dueDate == nil)
        #expect(task.dueTime == nil)
        #expect(task.reminders == [])
    }

    @Test func movingTheDateKeepsTheTimeAndTheReminders() throws {
        let task = try #require(applied(.dueDate(dueDay.adding(days: 1)), to: timedTask()))
        #expect(task.dueTime == halfPastTwo)
        #expect(task.reminders == [.fifteenMinutesBefore, .oneDayBefore])
    }

    @Test func movingTheTimeKeepsTheReminders() throws {
        let task = try #require(applied(.dueTime(fourPM), to: timedTask()))
        #expect(task.dueTime == fourPM)
        #expect(task.reminders == [.fifteenMinutesBefore, .oneDayBefore])
    }

    @Test func removingTheTimeClearsTheReminders() throws {
        let task = try #require(applied(.dueTime(nil), to: timedTask()))
        #expect(task.dueTime == nil)
        #expect(task.reminders == [])
    }

    @Test func addingATimeClearsTheAllDayReminders() throws {
        var dated = MutableTask(number: 1, dueDate: dueDay)
        dated.reminders = [.onTheDayAtNine]
        let task = try #require(applied(.dueTime(halfPastTwo), to: dated))
        #expect(task.dueTime == halfPastTwo)
        #expect(task.reminders == [])
    }

    @Test func remindersReplaceTheReminders() throws {
        let task = try #require(applied(.reminders([.atTime]), to: timedTask()))
        #expect(task.reminders == [.atTime])
        #expect(task.dueTime == halfPastTwo)
    }

    @Test func eachPresetHasTheKindOfItsList() {
        #expect(ReminderPreset.presets(of: .timed).count == 9)
        #expect(ReminderPreset.presets(of: .allDay) == [.onTheDayAtNine, .oneDayBeforeAtNine, .twoDaysBeforeAtNine, .oneWeekBeforeAtNine])
    }
}
