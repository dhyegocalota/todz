extension AppModel {
    public var destinationOptions: [DestinationOption] {
        visibleWorkspaces.flatMap { workspace in
            workspace.projects.map { DestinationOption(projectIdentifier: $0.identifier, workspaceName: workspace.name, projectName: $0.name) }
        }
    }

    // NB ADR 0137: the step shows only when several workspaces are visible, and only their projects are offered or remembered.
    public var choosesAddDestination: Bool {
        visibleWorkspaces.count > 1
    }

    public func addDestination(for surface: AddSurface, fallback: AddTaskDestination) -> AddTaskDestination {
        guard let remembered = destinationMemory.remembered(for: surface) else { return fallback }
        let isRememberedVisible = destinationOptions.contains { $0.projectIdentifier == remembered }
        guard isRememberedVisible else { return fallback }
        return AddTaskDestination(projectIdentifier: remembered, dueDate: fallback.dueDate)
    }

    public func rememberAddDestination(_ destination: AddTaskDestination, for surface: AddSurface) {
        let isVisible = destinationOptions.contains { $0.projectIdentifier == destination.projectIdentifier }
        guard isVisible else { return }
        destinationMemory.remember(projectIdentifier: destination.projectIdentifier, for: surface)
    }
}
