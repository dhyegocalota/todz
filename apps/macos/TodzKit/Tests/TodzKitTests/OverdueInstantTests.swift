import Foundation
import Testing
@testable import TodzKit

private let skippedDay = CalendarDate(year: 2026, month: 3, day: 8)
private let skippedTime = WallTime(hour: 2, minute: 30)
private let secondsPerMinute: TimeInterval = 60
private let yesterday = CalendarDate(year: 2026, month: 12, day: 2)
private let today = CalendarDate(year: 2026, month: 12, day: 3)
private let lateTime = WallTime(hour: 23, minute: 59)
private let project = Project(identifier: "p1", name: "Inbox", isInbox: true, createdAt: fixedInstant)

@Suite struct OverdueInstantTests {
    @Test func theBoardAndTheWidgetTimelineAgreeOnASpringForwardDay() throws {
        let timeZone = try ReminderFixtures.zone("America/New_York")
        var record = MutableTask(number: 1, title: "Review PR", dueDate: skippedDay)
        record.dueTime = skippedTime
        let board = OverdueBoard(open: [BoardTask(project: project, task: record.record)], today: skippedDay, wallTime: WallTime(hour: 1, minute: 0), timeZone: timeZone)
        let row = WidgetSnapshotTask(
            projectIdentifier: "p1", projectName: "Inbox", number: 1, title: "Review PR", dueDate: skippedDay,
            creatorLabel: nil, isOverdue: false, state: .open, dueTime: skippedTime
        )
        let snapshot = WidgetSnapshot(
            workspaceName: "Acme", day: skippedDay, timeZoneIdentifier: timeZone.identifier, open: [row], pending: [], doneToday: [], showsDayTemperature: false
        )
        let earlier = Date(timeIntervalSince1970: 0)
        #expect(WidgetTimelineMoments.of(snapshot: snapshot, after: earlier, timeZone: timeZone) == board.crossings.map(\.crossesAt))
    }

    @Test func aTaskDueAtTheEndOfYesterdayStillCrossesWithinTheCatchUpWindowAfterMidnight() throws {
        let timeZone = try ReminderFixtures.zone(harnessTimeZoneIdentifier)
        var record = MutableTask(number: 1, title: "Review PR", dueDate: yesterday)
        record.dueTime = lateTime
        let board = OverdueBoard(open: [BoardTask(project: project, task: record.record)], today: today, wallTime: WallTime(hour: 0, minute: 2), timeZone: timeZone)
        let instant = try ReminderFixtures.instant(2026, 12, 3, 0, 2, in: timeZone)
        #expect(board.due(at: instant, excluding: []).map(\.task.number) == [1])
        #expect(board.stillOverdue(Set(board.crossings.map(\.key))).map(\.task.number) == [1])
        #expect(board.due(at: instant.addingTimeInterval(10 * secondsPerMinute), excluding: []) == [])
    }
}
