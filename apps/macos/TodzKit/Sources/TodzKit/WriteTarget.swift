public enum WriteTarget: Hashable, Sendable {
    case newWorkspace
    case workspaceName(workspaceIdentifier: String)
    case workspaceRemoval(workspaceIdentifier: String)
    case newProject
    case projectName(projectIdentifier: String)
    case projectRemoval(projectIdentifier: String)
    case newTask(projectIdentifier: String)
    case taskField(TaskKey, TaskWriteField)
    case taskRemoval(TaskKey)
    case taskMove(TaskKey)

    var belongsToTheActiveWorkspace: Bool {
        switch self {
        case .newWorkspace, .workspaceName, .workspaceRemoval: false
        case .newProject, .projectName, .projectRemoval, .newTask, .taskField, .taskRemoval, .taskMove: true
        }
    }

    var keepsItsAnswerAcrossASwitch: Bool {
        switch self {
        case .newWorkspace, .workspaceName, .workspaceRemoval, .newProject, .projectName, .projectRemoval: true
        case .newTask, .taskField, .taskRemoval, .taskMove: false
        }
    }

    var goneBanner: AppBanner {
        switch self {
        case .newWorkspace, .workspaceName, .workspaceRemoval, .newProject: .workspaceGone
        case .projectName, .projectRemoval, .newTask, .taskField, .taskRemoval, .taskMove: .projectGone
        }
    }
}
