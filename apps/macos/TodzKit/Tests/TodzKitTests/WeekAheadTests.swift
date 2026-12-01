import Foundation
import Testing
@testable import TodzKit

private let inbox = Project(identifier: "inbox", name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let alpha = Project(identifier: "alpha", name: "Alpha", isInbox: false, createdAt: fixedInstant)
private let today = CalendarDate(year: 2026, month: 11, day: 24)

private func open(_ number: Int, dueDate: CalendarDate?, state: TaskState = .open) -> TaskRecord {
    MutableTask(number: number, dueDate: dueDate, state: state, completedAt: state == .done ? fixedInstant : nil).record
}

private func schedule(
    inboxTasks: [TaskRecord],
    alphaTasks: [TaskRecord] = [],
    pendingTasks: [PendingTask] = [],
    on day: CalendarDate = today,
    in timeZoneIdentifier: String = "America/Sao_Paulo"
) throws -> [UpcomingDay] {
    let timeZone = try #require(TimeZone(identifier: timeZoneIdentifier))
    var board = TaskBoard()
    board.merge(projectIdentifier: inbox.identifier, tasks: inboxTasks)
    board.merge(projectIdentifier: alpha.identifier, tasks: alphaTasks)
    let views = TaskViews(projects: [inbox, alpha], board: board, pendingTasks: pendingTasks, day: day, timeZone: timeZone)
    return views.upcomingSchedule
}

private func shape(_ weekAhead: WeekAhead) -> [String] {
    weekAhead.shownDays.map { "\($0.day.text): \($0.tasks.map { "\($0.project.identifier) \($0.task.number)" })" }
}

@Suite struct WeekAheadTests {
    @Test func theWindowIsTomorrowThroughTheSeventhDay() throws {
        let tasks = (0...9).map { open($0 + 1, dueDate: today.adding(days: $0)) }
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks), today: today)
        #expect(weekAhead.shownDays.map(\.day) == (1...7).map { today.adding(days: $0) })
        #expect(weekAhead.totalCount == 7)
    }

    @Test func todayOverdueAndTheEighthDayStayOut() throws {
        let tasks = [open(1, dueDate: today.adding(days: -2)), open(2, dueDate: today), open(3, dueDate: today.adding(days: 8)), open(4, dueDate: nil)]
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks), today: today)
        #expect(weekAhead.isEmpty)
        #expect(weekAhead.totalCount == 0)
        #expect(weekAhead.shownDays == [])
    }

    @Test func theWindowCrossesAMonthAndAYearBoundary() throws {
        let lateDecember = CalendarDate(year: 2026, month: 12, day: 28)
        let tasks = [open(1, dueDate: CalendarDate(year: 2026, month: 12, day: 29)), open(2, dueDate: CalendarDate(year: 2027, month: 1, day: 4)), open(3, dueDate: CalendarDate(year: 2027, month: 1, day: 5))]
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks, on: lateDecember), today: lateDecember)
        #expect(weekAhead.shownDays.map(\.day.text) == ["2026-12-29", "2027-01-04"])
    }

    @Test func daysAreInOrderAndTasksKeepTheirSidebarOrderWithinADay() throws {
        let later = today.adding(days: 3)
        let sooner = today.adding(days: 1)
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: [open(1, dueDate: later), open(2, dueDate: sooner)], alphaTasks: [open(1, dueDate: sooner)]), today: today)
        #expect(shape(weekAhead) == ["2026-11-25: [\"inbox 2\", \"alpha 1\"]", "2026-11-27: [\"inbox 1\"]"])
    }

    @Test func doneTasksAndPendingAddsAreNotCounted() throws {
        let tomorrow = today.adding(days: 1)
        let pending = PendingTask(projectIdentifier: inbox.identifier, idempotencyKey: "key", title: "Not yet", dueDate: tomorrow)
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: [open(1, dueDate: tomorrow, state: .done)], pendingTasks: [pending]), today: today)
        #expect(weekAhead.isEmpty)
    }

    @Test func theCapShowsEightRowsAndCountsTheRest() throws {
        let tasks = (1...12).map { open($0, dueDate: today.adding(days: 1 + ($0 - 1) / 4)) }
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks), today: today)
        #expect(weekAhead.totalCount == 12)
        #expect(weekAhead.shownKeys.count == WeekAhead.rowLimit)
        #expect(weekAhead.hiddenCount == 4)
        #expect(weekAhead.shownDays.map(\.tasks.count) == [4, 4])
        #expect(weekAhead.shownKeys.map(\.number) == Array(1...8))
    }

    @Test func theCapCutsInsideADayAndDropsTheDaysAfterIt() throws {
        let tasks = (1...10).map { open($0, dueDate: today.adding(days: 1)) } + [open(11, dueDate: today.adding(days: 2))]
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks), today: today)
        #expect(weekAhead.shownDays.map(\.tasks.count) == [8])
        #expect(weekAhead.hiddenCount == 3)
    }

    @Test func exactlyTheCapHidesNothing() throws {
        let tasks = (1...8).map { open($0, dueDate: today.adding(days: 2)) }
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks), today: today)
        #expect(weekAhead.hiddenCount == 0)
        #expect(weekAhead.shownKeys.count == 8)
    }

    @Test func theSameInstantIsADifferentDayInAnotherTimeZone() throws {
        let instant = Date(timeIntervalSince1970: 1_795_000_000)
        let tokyo = try #require(TimeZone(identifier: "Asia/Tokyo"))
        let losAngeles = try #require(TimeZone(identifier: "America/Los_Angeles"))
        let tokyoToday = CalendarDate.today(in: tokyo, at: instant)
        let losAngelesToday = CalendarDate.today(in: losAngeles, at: instant)
        #expect(tokyoToday != losAngelesToday)
        let tasks = [open(1, dueDate: tokyoToday.adding(days: 1)), open(2, dueDate: losAngelesToday.adding(days: 1))]
        let tokyoWeek = WeekAhead(schedule: try schedule(inboxTasks: tasks, on: tokyoToday, in: "Asia/Tokyo"), today: tokyoToday)
        let losAngelesWeek = WeekAhead(schedule: try schedule(inboxTasks: tasks, on: losAngelesToday, in: "America/Los_Angeles"), today: losAngelesToday)
        #expect(tokyoWeek.shownKeys.map(\.number) == [1])
        #expect(losAngelesWeek.shownKeys.map(\.number) == [2])
    }

    @Test func theWeekAcrossTheAutumnClockChangeStillHasSevenDays() throws {
        let eve = CalendarDate(year: 2026, month: 10, day: 31)
        let tasks = (1...8).map { open($0, dueDate: eve.adding(days: $0)) }
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks, on: eve, in: "America/New_York"), today: eve)
        #expect(weekAhead.shownDays.map(\.day.text) == ["2026-11-01", "2026-11-02", "2026-11-03", "2026-11-04", "2026-11-05", "2026-11-06", "2026-11-07"])
    }

    @Test func theWeekAcrossTheSpringClockChangeStillHasSevenDays() throws {
        let eve = CalendarDate(year: 2026, month: 3, day: 7)
        let tasks = (1...8).map { open($0, dueDate: eve.adding(days: $0)) }
        let weekAhead = WeekAhead(schedule: try schedule(inboxTasks: tasks, on: eve, in: "America/New_York"), today: eve)
        #expect(weekAhead.shownDays.map(\.day.text) == ["2026-03-08", "2026-03-09", "2026-03-10", "2026-03-11", "2026-03-12", "2026-03-13", "2026-03-14"])
    }
}
