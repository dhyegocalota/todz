import Foundation
import Testing
@testable import TodzKit

private let today = CalendarDate(year: 2026, month: 12, day: 1)
private let yesterday = CalendarDate(year: 2026, month: 11, day: 30)
private let morning = Date(timeIntervalSince1970: 1_796_112_000)
private let evening = Date(timeIntervalSince1970: 1_796_165_400)
private let secondsPerMinute: TimeInterval = 60

private func saoPaulo() throws -> TimeZone {
    try #require(TimeZone(identifier: harnessTimeZoneIdentifier))
}

private func row(number: Int, dueDate: CalendarDate?, dueTime: WallTime?, state: TaskState = .open) -> WidgetSnapshotTask {
    WidgetSnapshotTask(
        projectIdentifier: "inbox",
        projectName: "Inbox",
        number: number,
        title: "Task \(number)",
        dueDate: dueDate,
        creatorLabel: nil,
        isOverdue: false,
        state: state,
        dueTime: dueTime
    )
}

private func snapshot(open: [WidgetSnapshotTask], doneToday: [WidgetSnapshotTask] = []) -> WidgetSnapshot {
    WidgetSnapshot(
        workspaceName: "Acme",
        day: today,
        timeZoneIdentifier: harnessTimeZoneIdentifier,
        open: open,
        pending: [],
        doneToday: doneToday,
        showsDayTemperature: false
    )
}

private func moment(hour: Int, minute: Int) throws -> Date {
    WallTime(hour: hour, minute: minute).date(on: today, in: try saoPaulo()).addingTimeInterval(secondsPerMinute)
}

@Suite struct WidgetTimelineMomentsTests {
    @Test func eachTimedOpenTaskTurnsOverdueOneMinuteAfterItsTime() throws {
        let snapshot = snapshot(open: [
            row(number: 1, dueDate: today, dueTime: WallTime(hour: 14, minute: 30)),
            row(number: 2, dueDate: today, dueTime: WallTime(hour: 9, minute: 0)),
        ])
        let moments = WidgetTimelineMoments.of(snapshot: snapshot, after: morning, timeZone: try saoPaulo())
        #expect(moments == [try moment(hour: 9, minute: 0), try moment(hour: 14, minute: 30)])
    }

    @Test func aMomentAlreadyPastIsLeftOut() throws {
        let snapshot = snapshot(open: [
            row(number: 1, dueDate: today, dueTime: WallTime(hour: 9, minute: 0)),
            row(number: 2, dueDate: today, dueTime: WallTime(hour: 23, minute: 0)),
        ])
        #expect(WidgetTimelineMoments.of(snapshot: snapshot, after: evening, timeZone: try saoPaulo()) == [try moment(hour: 23, minute: 0)])
    }

    @Test func twoTasksAtTheSameTimeShareOneMoment() throws {
        let snapshot = snapshot(open: [
            row(number: 1, dueDate: today, dueTime: WallTime(hour: 14, minute: 30)),
            row(number: 2, dueDate: today, dueTime: WallTime(hour: 14, minute: 30)),
        ])
        #expect(WidgetTimelineMoments.of(snapshot: snapshot, after: morning, timeZone: try saoPaulo()).count == 1)
    }

    @Test func untimedTasksEarlierDaysAndDoneTasksAddNoMoment() throws {
        let snapshot = snapshot(
            open: [
                row(number: 1, dueDate: today, dueTime: nil),
                row(number: 2, dueDate: yesterday, dueTime: WallTime(hour: 14, minute: 30)),
            ],
            doneToday: [row(number: 3, dueDate: today, dueTime: WallTime(hour: 14, minute: 30), state: .done)]
        )
        #expect(WidgetTimelineMoments.of(snapshot: snapshot, after: morning, timeZone: try saoPaulo()) == [])
    }
}
