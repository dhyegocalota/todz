import Foundation
import Testing
@testable import TodzKit

private let projectIdentifier = "p1"
private let project = Project(identifier: projectIdentifier, name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let today = CalendarDate(year: 2026, month: 12, day: 3)
private let yesterday = CalendarDate(year: 2026, month: 12, day: 2)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let four = WallTime(hour: 16, minute: 0)
private let afterHalfPastTwo = WallTime(hour: 14, minute: 31)
private let secondsPerMinute: TimeInterval = 60

private func boardTask(_ number: Int, title: String = "Review PR", dueDate: CalendarDate?, dueTime: WallTime? = nil, state: TaskState = .open) -> BoardTask {
    var task = MutableTask(number: number, title: title, dueDate: dueDate, state: state)
    task.dueTime = dueTime
    return BoardTask(project: project, task: task.record)
}

private func board(_ open: [BoardTask], at wallTime: WallTime, in timeZone: TimeZone, on day: CalendarDate = today) -> OverdueBoard {
    OverdueBoard(open: open, today: day, wallTime: wallTime, timeZone: timeZone)
}

private func zone() throws -> TimeZone {
    try ReminderFixtures.zone(harnessTimeZoneIdentifier)
}

@Suite struct OverdueBoardTests {
    @Test func aTimedTaskCrossesAtTheFirstSecondOfTheMinuteAfterItsDueTime() throws {
        let timeZone = try zone()
        let current = board([boardTask(12, dueDate: today, dueTime: halfPastTwo)], at: WallTime(hour: 14, minute: 0), in: timeZone)
        let expected = try ReminderFixtures.instant(2026, 12, 3, 14, 31, in: timeZone)
        #expect(current.crossings.map(\.crossesAt) == [expected])
        #expect(current.crossings.map(\.task) == [RibbonTask(number: 12, title: "Review PR")])
    }

    @Test func theCountIsTodaysOpenTasksOverdueByTheDueRule() throws {
        let open = [
            boardTask(1, dueDate: yesterday),
            boardTask(2, dueDate: today, dueTime: halfPastTwo),
            boardTask(3, dueDate: today, dueTime: four),
            boardTask(4, dueDate: today),
            boardTask(5, dueDate: yesterday, state: .done)
        ]
        #expect(board(open, at: afterHalfPastTwo, in: try zone()).overdueCount == 2)
    }

    @Test func anUntimedTaskHasNoCrossing() throws {
        let open = [boardTask(1, dueDate: today), boardTask(2, dueDate: yesterday)]
        let current = board(open, at: afterHalfPastTwo, in: try zone())
        #expect(current.crossings == [])
        #expect(current.overdueCount == 1)
    }

    @Test func theNextCrossingIsTheSoonestAfterTheInstant() throws {
        let timeZone = try zone()
        let open = [boardTask(1, dueDate: today, dueTime: four), boardTask(2, dueDate: today, dueTime: halfPastTwo)]
        let current = board(open, at: WallTime(hour: 14, minute: 0), in: timeZone)
        let first = try ReminderFixtures.instant(2026, 12, 3, 14, 31, in: timeZone)
        let second = try ReminderFixtures.instant(2026, 12, 3, 16, 1, in: timeZone)
        #expect(current.nextCrossing(after: first) == second)
        #expect(current.nextCrossing(after: second) == nil)
    }

    @Test func aSpringForwardGapCrossesAtTheNextTimeThatExists() throws {
        let timeZone = try ReminderFixtures.zone("America/New_York")
        let skipped = CalendarDate(year: 2026, month: 3, day: 8)
        let dueTime = WallTime(hour: 2, minute: 30)
        let current = board([boardTask(1, dueDate: skipped, dueTime: dueTime)], at: WallTime(hour: 1, minute: 0), in: timeZone, on: skipped)
        let reminder = try #require(ReminderMoment.instant(preset: .atTime, dueDate: skipped, dueTime: dueTime, timeZone: timeZone))
        #expect(current.crossings.map(\.crossesAt) == [reminder.addingTimeInterval(secondsPerMinute)])
    }

    @Test func dueAtIsWithinFiveMinutesAndSkipsTheLedger() throws {
        let timeZone = try zone()
        let open = [boardTask(1, dueDate: today, dueTime: halfPastTwo), boardTask(2, dueDate: today, dueTime: WallTime(hour: 14, minute: 19))]
        let current = board(open, at: WallTime(hour: 14, minute: 33), in: timeZone)
        let instant = try ReminderFixtures.instant(2026, 12, 3, 14, 33, in: timeZone)
        let due = current.due(at: instant, excluding: [])
        #expect(due.map(\.task.number) == [1])
        let announced = Set(due.map(\.key.text))
        #expect(current.due(at: instant, excluding: announced) == [])
    }

    @Test func aRescheduledTaskHasANewKey() throws {
        let timeZone = try zone()
        let earlier = board([boardTask(12, dueDate: today, dueTime: halfPastTwo)], at: WallTime(hour: 14, minute: 0), in: timeZone)
        let later = board([boardTask(12, dueDate: today, dueTime: four)], at: WallTime(hour: 14, minute: 0), in: timeZone)
        #expect(earlier.crossings.map(\.key.text) != later.crossings.map(\.key.text))
    }

    @Test func stillOverdueDropsACompletedOrRescheduledTask() throws {
        let timeZone = try zone()
        let held = board([boardTask(12, dueDate: today, dueTime: halfPastTwo), boardTask(13, dueDate: today, dueTime: halfPastTwo)], at: WallTime(hour: 14, minute: 0), in: timeZone)
        let keys = Set(held.crossings.map(\.key))
        let later = board([boardTask(12, dueDate: today, dueTime: halfPastTwo)], at: WallTime(hour: 15, minute: 0), in: timeZone)
        #expect(later.stillOverdue(keys).map(\.task.number) == [12])
        let rescheduled = board([boardTask(12, dueDate: today, dueTime: four)], at: WallTime(hour: 15, minute: 0), in: timeZone)
        #expect(rescheduled.stillOverdue(keys) == [])
    }

    @Test func theKeyTextNamesTheTaskAndItsDueInstant() {
        let key = OverdueKey(taskKey: TaskKey(projectIdentifier: projectIdentifier, number: 12), dueDate: today, dueTime: halfPastTwo)
        #expect(key.text == "overdue.p1.12.2026-12-03T14:30")
    }
}
