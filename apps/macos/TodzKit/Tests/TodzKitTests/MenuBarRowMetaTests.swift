import Testing
@testable import TodzKit

private let inbox = Project(identifier: "inbox", name: "Inbox", isInbox: true, createdAt: fixedInstant)
private let website = Project(identifier: "website", name: "Website relaunch", isInbox: false, createdAt: fixedInstant)
private let today = CalendarDate(year: 2026, month: 11, day: 27)
private let yesterday = CalendarDate(year: 2026, month: 11, day: 26)
private let halfPastTwo = WallTime(hour: 14, minute: 30)
private let midday = WallTime(hour: 12, minute: 0)
private let evening = WallTime(hour: 18, minute: 0)

private func task(
    project: Project = inbox,
    dueDate: CalendarDate? = today,
    dueTime: WallTime? = nil,
    reminders: [ReminderPreset] = [],
    createdBy: ChangeActor = .owner,
    workspaceName: String? = "Northwind Studio"
) -> BoardTask {
    var record = MutableTask(number: 1, dueDate: dueDate)
    record.dueTime = dueTime
    record.reminders = reminders
    record.createdBy = createdBy
    return BoardTask(project: project, task: record.record, workspaceName: workspaceName)
}

private func meta(of boardTask: BoardTask, wallTime: WallTime = midday, shownWorkspaceCount: Int = 1) -> MenuBarRowMeta {
    MenuBarRowMeta(task: boardTask, today: today, wallTime: wallTime, shownWorkspaceCount: shownWorkspaceCount)
}

@Suite struct MenuBarRowMetaTests {
    @Test func aPlainInboxTaskDueTodayInOneWorkspaceHasNothingToSay() {
        #expect(meta(of: task()).isEmpty)
    }

    @Test func theInboxHidesItsTagAndAProjectShowsItsName() {
        #expect(meta(of: task()).projectName == nil)
        #expect(meta(of: task(project: website)).projectName == "Website relaunch")
    }

    @Test func oneWorkspaceHidesTheWorkspaceAndSeveralShowIt() {
        #expect(meta(of: task()).workspaceName == nil)
        #expect(meta(of: task(), shownWorkspaceCount: 2).workspaceName == "Northwind Studio")
    }

    @Test func overdueOnlyWhenTheDueDateIsBeforeToday() {
        #expect(meta(of: task(dueDate: yesterday)).due?.isOverdue == true)
        #expect(meta(of: task(dueDate: yesterday)).due?.day == .other(yesterday))
        #expect(meta(of: task(dueDate: today)).due == nil)
        #expect(meta(of: task(dueDate: nil)).due == nil)
    }

    @Test func aTimedTaskDueTodayIsOverdueOnceItsTimeIsEarlierThanNow() {
        let timed = task(dueTime: halfPastTwo)
        #expect(meta(of: timed, wallTime: evening).due?.isOverdue == true)
        #expect(meta(of: timed, wallTime: midday).due?.isOverdue == false)
        #expect(meta(of: timed, wallTime: halfPastTwo).due?.isOverdue == false)
    }

    @Test func aTimedTaskDueTodayAlwaysSaysItsTimeAndAnUntimedOneStaysSilent() {
        let phrase = meta(of: task(dueTime: halfPastTwo)).due
        #expect(phrase?.day == .today)
        #expect(phrase?.time == halfPastTwo)
        #expect(meta(of: task(dueTime: nil), wallTime: evening).due == nil)
    }

    @Test func aTaskWithRemindersSaysSo() {
        #expect(meta(of: task(dueTime: halfPastTwo, reminders: [.fifteenMinutesBefore])).hasReminders)
        #expect(!meta(of: task(dueTime: halfPastTwo)).hasReminders)
    }

    @Test func anAgentTaskSaysNothingMoreThanAHumanTask() {
        #expect(meta(of: task(createdBy: .agent(clientName: "Claude Code"))) == meta(of: task()))
        #expect(meta(of: task(project: website, createdBy: .agent(clientName: "Codex"))) == meta(of: task(project: website)))
    }

    @Test func theSecondLineSaysTheDueTheRemindersTheProjectAndTheWorkspaceButNeverTheAgent() {
        #expect(meta(of: task(dueDate: yesterday)).hasSubline)
        #expect(meta(of: task(dueTime: halfPastTwo)).hasSubline)
        #expect(meta(of: task(reminders: [.onTheDayAtNine])).hasSubline)
        #expect(meta(of: task(project: website)).hasSubline)
        #expect(meta(of: task(), shownWorkspaceCount: 2).hasSubline)
        #expect(!meta(of: task(createdBy: .agent(clientName: "Codex"))).hasSubline)
        #expect(!meta(of: task()).hasSubline)
    }

    @Test func anySayingMakesTheMetaNotEmpty() {
        #expect(!meta(of: task(dueDate: yesterday)).isEmpty)
        #expect(!meta(of: task(dueTime: halfPastTwo)).isEmpty)
        #expect(!meta(of: task(project: website)).isEmpty)
        #expect(meta(of: task(createdBy: .agent(clientName: "Codex"))).isEmpty)
        #expect(!meta(of: task(), shownWorkspaceCount: 2).isEmpty)
    }
}
