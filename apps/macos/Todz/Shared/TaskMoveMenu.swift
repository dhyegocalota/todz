import SwiftUI
import TodzKit

private let untitledSection = String()

struct TaskMoveMenu<Label: View>: View {
    let key: TaskKey
    let model: AppModel
    @ViewBuilder let label: () -> Label

    var body: some View {
        Menu {
            ForEach(model.visibleWorkspaces, id: \.identifier) { workspace in
                Section(sectionTitle(of: workspace)) {
                    ForEach(projects(of: workspace), id: \.identifier) { project in
                        Button(project.name) { move(to: project) }
                    }
                }
            }
        } label: {
            label()
        }
        .disabled(model.moveTargets(of: key).isEmpty)
    }

    private func sectionTitle(of workspace: Workspace) -> String {
        model.choosesAddDestination ? workspace.name : untitledSection
    }

    private func projects(of workspace: Workspace) -> [Project] {
        workspace.projects.filter { $0.identifier != key.projectIdentifier }
    }

    private func move(to project: Project) {
        Task { await model.move(task: key, toProject: project.identifier) }
    }
}
