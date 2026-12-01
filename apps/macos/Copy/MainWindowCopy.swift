enum MainWindowCopy {
    static func workspaceTag(workspaceName: String, projectName: String) -> String {
        "\(workspaceName) · \(projectName)"
    }

    static func newProjectHelp(workspaceName: String) -> String {
        Localized.text("Adds a project to \(workspaceName)")
    }

    static let windowTitle = "todz"
    static var inbox: String { Localized.text("Inbox") }
    static var today: String { Localized.text("Today") }
    static var upcoming: String { Localized.text("Upcoming") }
    static var done: String { Localized.text("Done") }
    static var projects: String { Localized.text("Projects") }
    static var doneToday: String { Localized.text("Done Today") }
    static var tomorrow: String { Localized.text("Tomorrow") }
    static var todayGroup: String { Localized.text("Today") }
    static var yesterday: String { Localized.text("Yesterday") }
    static var newWorkspace: String { Localized.text("New Workspace…") }
    static var allWorkspaces: String { Localized.text("All Workspaces") }
    static var showAlongside: String { Localized.text("Show Alongside") }
    static var newProject: String { Localized.text("New Project…") }
    static var newProjectButton: String { Localized.text("New Project") }
    static var renameProject: String { Localized.text("Rename…") }
    static var deleteProject: String { Localized.text("Delete Project…") }
    static var renameWorkspace: String { Localized.text("Rename Workspace…") }
    static var deleteWorkspace: String { Localized.text("Delete Workspace…") }
    static var signOut: String { Localized.text("Sign Out") }
    static var newTask: String { Localized.text("New Task") }
    static var refresh: String { Localized.text("Refresh") }
    static var moveUp: String { Localized.text("Move Up") }
    static var moveDown: String { Localized.text("Move Down") }
    static var markDone: String { Localized.text("Mark as Done") }
    static var markNotDone: String { Localized.text("Mark as Not Done") }
    static var deleteTask: String { Localized.text("Delete Task…") }
    static var showInspector: String { Localized.text("Show Inspector") }
    static var hideInspector: String { Localized.text("Hide Inspector") }
    static var taskMenu: String { Localized.text("Task") }
    static var addPlaceholder: String { Localized.text("Add a task") }
    static var loading: String { Localized.text("Loading…") }
    static var tryAgain: String { Localized.text("Try Again") }
    static var dismiss: String { Localized.text("Dismiss") }
    static var inboxEmptyTitle: String { Localized.text("Inbox zero") }
    static var inboxEmptyBody: String { Localized.text("Tasks from you and your agents land here first.") }
    static var todayEmptyTitle: String { Localized.text("A clear day") }
    static var todayEmptyBody: String { Localized.text("Add a task above, or ask an agent to plan your day.") }
    static var upcomingEmptyTitle: String { Localized.text("Nothing scheduled") }
    static var upcomingEmptyBody: String { Localized.text("Give a task a due date and it shows up here.") }
    static var doneEmptyTitle: String { Localized.text("Nothing done yet") }
    static var doneEmptyBody: String { Localized.text("Check a task off and it lands here.") }
    static var projectEmptyTitle: String { Localized.text("All clear") }
    static var projectEmptyBody: String { Localized.text("Press ⌘N to add the next task.") }
}
