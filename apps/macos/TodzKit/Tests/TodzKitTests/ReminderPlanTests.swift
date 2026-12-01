import Foundation
import Testing
@testable import TodzKit

private let saoPaulo = "America/Sao_Paulo"
private let dueDay = ReminderFixtures.dueDay
private let manyTaskCount = 30

private func task(
    _ number: Int,
    dueDate: CalendarDate? = dueDay,
    dueTime: WallTime? = ReminderFixtures.halfPastTwo,
    reminders: [ReminderPreset],
    state: TaskState = .open
) -> ReminderTask {
    ReminderFixtures.task(number: number, dueDate: dueDate, dueTime: dueTime, reminders: reminders, state: state)
}

private func at(_ day: Int, _ hour: Int, _ minute: Int, in timeZone: TimeZone) throws -> Date {
    try ReminderFixtures.instant(2026, 12, day, hour, minute, in: timeZone)
}

@Suite struct ReminderPlanTests {
    @Test func eachReminderOfAnOpenTaskIsPlannedSoonestFirst() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let plan = ReminderPlan(tasks: [task(1, reminders: [.atTime, .oneDayBefore])], timeZone: timeZone)
        #expect(plan.reminders.map(\.identifier) == ["reminder.acme-inbox.1.1_day_before", "reminder.acme-inbox.1.at_time"])
        #expect(plan.reminders.map(\.fireAt) == [try at(3, 14, 30, in: timeZone), try at(4, 14, 30, in: timeZone)])
    }

    @Test func aPlannedReminderCarriesWhatTheNotificationShows() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let reminder = try #require(ReminderPlan(tasks: [task(1, reminders: [.fifteenMinutesBefore])], timeZone: timeZone).reminders.first)
        #expect(reminder.key == TaskKey(projectIdentifier: ReminderFixtures.projectIdentifier, number: 1))
        #expect(reminder.preset == .fifteenMinutesBefore)
        #expect(reminder.title == "Call the bank")
        #expect(reminder.dueDate == dueDay)
        #expect(reminder.dueTime == ReminderFixtures.halfPastTwo)
        #expect(reminder.components == DateComponents(year: 2026, month: 12, day: 4, hour: 14, minute: 15))
    }

    @Test func doneTasksTasksWithoutReminderAndRemindersOfTheWrongKindAreNotPlanned() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let tasks = [
            task(1, reminders: [.atTime], state: .done),
            task(2, reminders: []),
            task(3, dueDate: nil, dueTime: nil, reminders: [.onTheDayAtNine]),
            task(4, reminders: [.onTheDayAtNine]),
            task(5, dueTime: nil, reminders: [.atTime]),
        ]
        #expect(ReminderPlan(tasks: tasks, timeZone: timeZone).reminders == [])
    }

    @Test func theOpenTasksAreKnownEvenWithoutReminders() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let plan = ReminderPlan(tasks: [task(1, reminders: []), task(2, reminders: [.atTime], state: .done)], timeZone: timeZone)
        #expect(plan.openTasks == [TaskKey(projectIdentifier: ReminderFixtures.projectIdentifier, number: 1)])
    }

    @Test func pendingSkipsMomentsThatArePastOrNow() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let plan = ReminderPlan(tasks: [task(1, reminders: [.atTime, .oneDayBefore])], timeZone: timeZone)
        #expect(plan.pending(now: try at(3, 14, 30, in: timeZone)).map(\.preset) == [.atTime])
        #expect(plan.pending(now: try at(4, 14, 30, in: timeZone)) == [])
    }

    @Test func pendingKeepsTheFortyEightSoonest() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let tasks = (1...manyTaskCount).map { number in
            task(number, dueTime: WallTime(hour: number % 24, minute: number), reminders: [.atTime, .twoDaysBefore])
        }
        let plan = ReminderPlan(tasks: tasks, timeZone: timeZone)
        let pending = plan.pending(now: try at(1, 0, 0, in: timeZone))
        #expect(pending.count == ReminderPlan.maximumPending)
        #expect(pending == Array(plan.reminders.prefix(ReminderPlan.maximumPending)))
    }

    @Test func theNextMomentIsTheSoonestStrictlyAfter() throws {
        let timeZone = try ReminderFixtures.zone(saoPaulo)
        let plan = ReminderPlan(tasks: [task(1, reminders: [.atTime, .oneHourBefore])], timeZone: timeZone)
        #expect(plan.nextMoment(after: try at(4, 9, 0, in: timeZone)) == (try at(4, 13, 30, in: timeZone)))
        #expect(plan.nextMoment(after: try at(4, 13, 30, in: timeZone)) == (try at(4, 14, 30, in: timeZone)))
        #expect(plan.nextMoment(after: try at(4, 14, 30, in: timeZone)) == nil)
    }

    @Test func identifiersNameTheTaskAndThePreset() {
        let key = TaskKey(projectIdentifier: "acme-launch", number: 12)
        #expect(ReminderIdentifier.reminder(key: key, preset: .oneWeekBeforeAtNine) == "reminder.acme-launch.12.1_week_before_at_9")
        #expect(ReminderIdentifier.snooze(key: key) == "snooze.acme-launch.12")
        #expect(ReminderIdentifier.snoozedKey(of: "snooze.acme-launch.12") == key)
        #expect(ReminderIdentifier.snoozedKey(of: "snooze.acme-launch.twelve") == nil)
        #expect(ReminderIdentifier.snoozedKey(of: "reminder.acme-launch.12.at_time") == nil)
        #expect(ReminderIdentifier.isOwned("reminder.acme-launch.12.at_time"))
        #expect(ReminderIdentifier.isOwned("snooze.acme-launch.12"))
        #expect(!ReminderIdentifier.isOwned("update.available"))
    }
}
