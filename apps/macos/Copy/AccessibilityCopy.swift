import TodzKit

enum AccessibilityCopy {
    static var rowValueOpen: String { Localized.text("Open") }
    static var rowValueDone: String { Localized.text("Done") }
    static var refreshing: String { Localized.text("Refreshing") }
    static var addTask: String { Localized.text("Add") }
    static var notchPopover: String { Localized.text("todz, Today") }
    static var rowOpensWindow: String { Localized.text("Shows it in the todz window.") }
    static var disclosureCollapsed: String { Localized.text("Collapsed") }
    static var disclosureExpanded: String { Localized.text("Expanded") }
    static var markedDone: String { Localized.text("Done") }
    static var glanceOpensToday: String { Localized.text("Opens Today in the todz window.") }

    static func checkboxOpen(title: String) -> String {
        Localized.text("Mark \(title) as done")
    }

    static func checkboxDone(title: String) -> String {
        Localized.text("Mark \(title) as not done")
    }

    static func tomorrowLabel(title: String) -> String {
        Localized.text("Move \(title) to tomorrow")
    }

    static func noDateLabel(title: String) -> String {
        Localized.text("Remove the due date from \(title)")
    }

    static func dayCloseOpened(count: Int) -> String {
        Localized.text("Close the day, \(count) left")
    }

    static func announcement(of outcome: LingerOutcome) -> String {
        switch outcome {
        case .done: markedDone
        case .dueTomorrow, .noDueDate: MenuBarCopy.result(of: outcome)
        }
    }

    static func switcher(name: String) -> String {
        Localized.text("Workspace, \(name)")
    }

    static func openCount(count: Int) -> String {
        Localized.text("\(count) open")
    }

    static func menuBarCount(count: Int) -> String {
        Localized.text("todz, \(count) left today")
    }

    static func menuBarCount(count: Int, overdue: Int) -> String {
        Localized.text("todz, \(count) left today, \(overdue) overdue")
    }

    static func menuBarOverdue(count: Int) -> String {
        Localized.text("todz, \(count) overdue")
    }

    static func menuBarOverdueTask(_ task: RibbonTask) -> String {
        Localized.text("todz, overdue: \(MenuBarCopy.ribbonTask(task))")
    }

    static func notchGlance(left: Int) -> String {
        Localized.text("todz, Today: \(left) left")
    }

    static func notchGlance(left: Int, overdue: Int) -> String {
        Localized.text("todz, Today: \(left) left, \(overdue) overdue")
    }

    static func menuBarRibbon(_ content: RibbonContent) -> String {
        switch content {
        case let .remaining(left, next): Localized.text("todz, \(left) left today. Next: \(MenuBarCopy.ribbonTask(next))")
        case let .last(next): Localized.text("todz, last one today: \(MenuBarCopy.ribbonTask(next))")
        case let .reminder(task, time): Localized.text("todz, reminder: \(ReminderCopy.ribbonLine(time: time, title: task.title))")
        case let .overdue(.task(task)): menuBarOverdueTask(task)
        case let .overdue(.batch(count)): menuBarOverdue(count: count)
        }
    }

    static func morningGlance(count: Int) -> String {
        Localized.text("Today, \(count) left")
    }

    static func todayIn(workspace: String) -> String {
        Localized.text("Today in \(workspace)")
    }
}
