import SwiftUI
import TodzKit
import WidgetKit

private let titleLineLimit = 3

struct NextUpTask: View {
    let task: WidgetSnapshotTask
    let widgetDay: WidgetDay
    let isWashShown: Bool

    var body: some View {
        content
            .overdueWash(task: task, widgetDay: widgetDay, isShown: isWashShown && task.key != nil)
    }

    private var content: some View {
        HStack(alignment: .firstTextBaseline) {
            marker
            VStack(alignment: .leading) {
                Text(task.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .lineLimit(titleLineLimit)
                    .truncationMode(.tail)
                if let dueLine {
                    HStack {
                        Text(dueLine)
                        if task.hasReminders {
                            WidgetReminderGlyph()
                        }
                    }
                    .font(.callout)
                    .foregroundStyle(widgetDay.isOverdue(task) ? Color.red : Color.secondary)
                }
                if task.isProjectTagShown {
                    Text(task.projectName)
                        .background(.fill.quaternary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                if let creatorLabel = task.creatorLabel {
                    Text(TaskRowCopy.via(client: creatorLabel))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint(AccessibilityCopy.rowOpensWindow)
        }
    }

    @ViewBuilder private var marker: some View {
        switch task.key {
        case let .some(key):
            WidgetCheckbox(task: task, key: key)
                .widgetAccentable()
        case .none:
            PendingMarker()
        }
    }

    private var dueLine: String? {
        guard task.key != nil else { return TaskRowCopy.pending }
        return widgetDay.dueText(of: task)
    }
}
