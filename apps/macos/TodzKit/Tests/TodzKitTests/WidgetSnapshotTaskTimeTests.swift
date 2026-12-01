import Foundation
import Testing
@testable import TodzKit

private let inbox = Project(identifier: "inbox", name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let acme = Workspace(identifier: "acme", name: "Acme", createdAt: fixedInstant, projects: [inbox])
private let today = CalendarDate(year: 2026, month: 12, day: 1)
private let yesterday = CalendarDate(year: 2026, month: 11, day: 30)
private let tomorrow = CalendarDate(year: 2026, month: 12, day: 2)
private let halfPastTwo = WallTime(hour: 14, minute: 30)

private func row(dueDate: CalendarDate?, dueTime: WallTime?, hasReminders: Bool = false) -> WidgetSnapshotTask {
    WidgetSnapshotTask(
        projectIdentifier: inbox.identifier,
        projectName: inbox.name,
        number: 1,
        title: "Call the bank",
        dueDate: dueDate,
        creatorLabel: nil,
        isOverdue: false,
        state: .open,
        dueTime: dueTime,
        hasReminders: hasReminders
    )
}

private func boardTask(dueTime: WallTime?, reminders: [ReminderPreset]) -> BoardTask {
    var record = MutableTask(number: 1, title: "Call the bank", dueDate: today)
    record.dueTime = dueTime
    record.reminders = reminders
    return BoardTask(project: inbox, task: record.record)
}

@Suite struct WidgetSnapshotTaskTimeTests {
    @Test func aRowCarriesTheTasksDueTimeAndWhetherItHasReminders() {
        let timed = WidgetSnapshotTask.of(
            boardTask(dueTime: halfPastTwo, reminders: [.fifteenMinutesBefore]),
            workspace: acme,
            isWorkspaceTagged: false,
            day: today
        )
        #expect(timed.dueTime == halfPastTwo)
        #expect(timed.hasReminders)
        let plain = WidgetSnapshotTask.of(boardTask(dueTime: nil, reminders: []), workspace: acme, isWorkspaceTagged: false, day: today)
        #expect(plain.dueTime == nil)
        #expect(!plain.hasReminders)
    }

    @Test func aRowKeepsItsTimeWhenItsStateChanges() {
        let toggled = row(dueDate: today, dueTime: halfPastTwo, hasReminders: true).setting(state: .done)
        #expect(toggled.dueTime == halfPastTwo)
        #expect(toggled.hasReminders)
    }

    @Test func aRowRoundTripsThroughTheOwnerCoding() throws {
        let timed = row(dueDate: today, dueTime: halfPastTwo, hasReminders: true)
        let data = try OwnerCoding.encoder().encode(timed)
        #expect(try OwnerCoding.decoder().decode(WidgetSnapshotTask.self, from: data) == timed)
    }

    @Test func aRowFromAnOlderAppsFileDecodesWithoutATimeOrReminders() throws {
        let data = try OwnerCoding.encoder().encode(row(dueDate: today, dueTime: halfPastTwo, hasReminders: true))
        var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "due_time")
        object.removeValue(forKey: "has_reminders")
        let olderFile = try JSONSerialization.data(withJSONObject: object)
        let decoded = try OwnerCoding.decoder().decode(WidgetSnapshotTask.self, from: olderFile)
        #expect(decoded.dueTime == nil)
        #expect(!decoded.hasReminders)
        #expect(decoded.title == "Call the bank")
    }

    @Test func aTimedRowDueTodayIsPastDueOnceItsMinuteHasPassed() {
        let timed = row(dueDate: today, dueTime: halfPastTwo)
        #expect(timed.isPastDue(on: today, at: WallTime(hour: 14, minute: 31)))
        #expect(!timed.isPastDue(on: today, at: halfPastTwo))
        #expect(!timed.isPastDue(on: today, at: WallTime(hour: 8, minute: 0)))
    }

    @Test func anUntimedRowDueTodayIsNeverPastDueButAnEarlierDayAlwaysIs() {
        #expect(!row(dueDate: today, dueTime: nil).isPastDue(on: today, at: WallTime(hour: 23, minute: 59)))
        #expect(row(dueDate: yesterday, dueTime: nil).isPastDue(on: today, at: WallTime(hour: 0, minute: 0)))
        #expect(!row(dueDate: tomorrow, dueTime: halfPastTwo).isPastDue(on: today, at: WallTime(hour: 23, minute: 59)))
        #expect(!row(dueDate: nil, dueTime: nil).isPastDue(on: today, at: WallTime(hour: 23, minute: 59)))
    }
}
