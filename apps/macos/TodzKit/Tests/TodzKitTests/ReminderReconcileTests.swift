import Foundation
import Testing
@testable import TodzKit

private let saoPaulo = "America/Sao_Paulo"
private let foreignIdentifier = "update.available"
private let openKey = TaskKey(projectIdentifier: ReminderFixtures.projectIdentifier, number: 1)
private let goneKey = TaskKey(projectIdentifier: ReminderFixtures.projectIdentifier, number: 9)

private func plan(_ tasks: [ReminderTask]) throws -> ReminderPlan {
    ReminderPlan(tasks: tasks, timeZone: try ReminderFixtures.zone(saoPaulo))
}

private func applied(_ reconcile: ReminderReconcile, to pending: [PendingReminder]) -> [PendingReminder] {
    pending.filter { !reconcile.removals.contains($0.identifier) } + reconcile.additions.map(\.pending)
}

private func foreign(_ identifier: String) -> PendingReminder {
    PendingReminder(identifier: identifier, title: "Other", dueDate: nil, dueTime: nil, components: DateComponents(hour: 9))
}

@Suite struct ReminderReconcileTests {
    @Test func nothingPendingAddsEveryWantedReminder() throws {
        let wanted = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime, .oneHourBefore])]).reminders
        let reconcile = ReminderReconcile(wanted: wanted, pending: [], openTasks: [openKey])
        #expect(reconcile.removals == [])
        #expect(reconcile.additions == wanted)
    }

    @Test func aSecondRunOnTheSameBoardHasNothingToDo() throws {
        let wanted = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime, .oneHourBefore])]).reminders
        let first = ReminderReconcile(wanted: wanted, pending: [], openTasks: [openKey])
        let second = ReminderReconcile(wanted: wanted, pending: applied(first, to: []), openTasks: [openKey])
        #expect(second.isEmpty)
    }

    @Test func aRenamedTaskReplacesItsReminder() throws {
        let before = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime])]).reminders
        let after = try plan([ReminderFixtures.task(number: 1, title: "Call the bank about the card", reminders: [.atTime])]).reminders
        let reconcile = ReminderReconcile(wanted: after, pending: before.map(\.pending), openTasks: [openKey])
        #expect(reconcile.removals == ["reminder.acme-inbox.1.at_time"])
        #expect(reconcile.additions == after)
    }

    @Test func aMovedTimeReplacesItsReminder() throws {
        let before = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime])]).reminders
        let after = try plan([ReminderFixtures.task(number: 1, dueTime: WallTime(hour: 16, minute: 0), reminders: [.atTime])]).reminders
        let reconcile = ReminderReconcile(wanted: after, pending: before.map(\.pending), openTasks: [openKey])
        #expect(reconcile.removals == ["reminder.acme-inbox.1.at_time"])
        #expect(reconcile.additions == after)
    }

    @Test func aReminderNoLongerWantedIsRemovedAndTheRestKept() throws {
        let before = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime, .oneHourBefore])]).reminders
        let after = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime])]).reminders
        let reconcile = ReminderReconcile(wanted: after, pending: before.map(\.pending), openTasks: [openKey])
        #expect(reconcile.removals == ["reminder.acme-inbox.1.1_hour_before"])
        #expect(reconcile.additions == [])
    }

    @Test func aDoneOrDeletedTaskLeavesNoReminderAndNoSnooze() throws {
        let before = try plan([ReminderFixtures.task(number: 1, reminders: [.atTime])]).reminders
        let snooze = foreign(ReminderIdentifier.snooze(key: openKey))
        let reconcile = ReminderReconcile(wanted: [], pending: before.map(\.pending) + [snooze], openTasks: [])
        #expect(reconcile.removals == ["reminder.acme-inbox.1.at_time", "snooze.acme-inbox.1"])
    }

    @Test func aSnoozeOfAnOpenTaskStays() {
        let snooze = foreign(ReminderIdentifier.snooze(key: openKey))
        #expect(ReminderReconcile(wanted: [], pending: [snooze], openTasks: [openKey]).isEmpty)
    }

    @Test func aSnoozeOfAnUnknownTaskOrAMalformedOneIsRemoved() {
        let pending = [foreign(ReminderIdentifier.snooze(key: goneKey)), foreign("snooze.acme-inbox.nine")]
        let reconcile = ReminderReconcile(wanted: [], pending: pending, openTasks: [openKey])
        #expect(reconcile.removals == ["snooze.acme-inbox.9", "snooze.acme-inbox.nine"])
    }

    @Test func anotherFeaturesRequestIsNeverTouched() {
        #expect(ReminderReconcile(wanted: [], pending: [foreign(foreignIdentifier)], openTasks: []).isEmpty)
    }
}
