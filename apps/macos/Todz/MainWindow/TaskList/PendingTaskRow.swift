import SwiftUI
import TodzKit

private let pendingSymbol = "circle.dashed"

struct PendingTaskRow: View {
    let task: PendingTask
    let item: SidebarItem
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: ComfortMetrics.Spacing.small) {
            Image(systemName: pendingSymbol)
                .font(.title3)
                .imageScale(.large)
                .foregroundStyle(.secondary)
                .frame(width: ComfortMetrics.HitTarget.window, height: ComfortMetrics.HitTarget.window)
            VStack(alignment: .leading) {
                TaskRowTitle(title: task.title, isDone: false)
                    .font(.title3)
                if !details.isEmpty {
                    TaskRowSubline(details: details)
                }
            }
            Spacer()
        }
        .padding(.horizontal, ComfortMetrics.Spacing.medium)
        .padding(.vertical, ComfortMetrics.Spacing.small)
        .frame(minHeight: ComfortMetrics.RowHeight.windowRow)
        .help(TaskRowCopy.pendingHelp)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(task.title)
        .accessibilityValue(details.spokenValue(state: TaskRowCopy.pending, today: model.today, timeZone: model.timeZone))
    }

    private var details: TaskRowDetails {
        let project = model.shownWorkspaces.flatMap(\.projects).first { $0.identifier == task.projectIdentifier }
        return TaskRowDetails(pendingTask: task, projectName: project?.name, workspaceName: model.taggedWorkspaceName[task.projectIdentifier], item: item, today: model.today)
    }
}
