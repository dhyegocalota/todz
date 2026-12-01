import SwiftUI
import TodzKit

struct SidebarView: View {
    let workspace: Workspace
    @Environment(AppModel.self) private var model
    @Environment(\.sidebarRowSize) private var systemRowSize

    var body: some View {
        VStack(spacing: 0) {
            WorkspaceSwitcher(workspace: workspace, isMainWindow: true)
            list
            NewProjectButton(workspace: workspace)
        }
    }

    private var list: some View {
        List(selection: selection) {
            Section {
                ForEach(SidebarItem.views, id: \.self) { item in
                    if let title = item.title(in: workspace) {
                        Label(title, systemImage: item.symbol)
                            .openCountBadge(model.openCount(of: item))
                            .titleFlightSource(item: item)
                            .tag(item)
                            .taskDropTarget(projectIdentifier: item == .inbox ? inboxIdentifier : nil)
                    }
                }
            }
            Section {
                ForEach(projects, id: \.identifier) { project in
                    ProjectRow(project: project)
                }
            } header: {
                Text(MainWindowCopy.projects)
            }
            Section {
                Label(KeyScreenCopy.title, systemImage: SidebarItem.connectAgent.symbol)
                    .tag(SidebarItem.connectAgent)
            }
        }
        .listStyle(.sidebar)
        .environment(\.sidebarRowSize, SidebarRowSize.comfortable(from: systemRowSize))
    }

    private var inboxIdentifier: String? {
        workspace.projects.first(where: \.isInbox)?.identifier
    }

    private var projects: [Project] {
        model.shownWorkspaces.flatMap(\.projects).filter { !$0.isInbox }
    }

    private var selection: Binding<SidebarItem?> {
        Binding {
            model.selectedItem
        } set: { item in
            guard let item else { return }
            model.selectedItem = item
        }
    }
}
