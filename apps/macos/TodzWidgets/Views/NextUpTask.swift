import SwiftUI
import TodzKit
import WidgetKit

private let titleLineLimit = 3
private let excerptLineLimit = 2
private let overdueLineLimit = 2

struct NextUpTask: View {
    let task: WidgetSnapshotTask
    let widgetDay: WidgetDay
    let openCount: Int
    let isWashShown: Bool

    var body: some View {
        content
            .overdueWash(task: task, widgetDay: widgetDay, isShown: isWashShown && task.key != nil)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.extraSmall) {
            VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.extraSmall) {
                Text(task.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .lineLimit(titleLineLimit)
                    .truncationMode(.tail)
                if let excerptText {
                    Text(excerptText)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(excerptLineLimit)
                        .truncationMode(.tail)
                }
                dueLine
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint(AccessibilityCopy.rowOpensWindow)
            Spacer()
            HStack {
                marker
                Spacer()
                Text(MenuBarCopy.left(count: openCount))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .todzCountTransition()
                    .invalidatableContent()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder private var dueLine: some View {
        switch (task.key, widgetDay.dueText(of: task)) {
        case (.none, _):
            Text(TaskRowCopy.pending)
                .font(.callout)
                .foregroundStyle(.secondary)
        case let (.some, .some(dueText)) where widgetDay.isOverdue(task):
            WidgetOverdueLabel(text: dueText, lineLimit: overdueLineLimit)
        case let (.some, .some(dueText)):
            HStack {
                Text(dueText)
                if task.hasReminders {
                    WidgetReminderGlyph()
                }
            }
            .font(.callout)
            .foregroundStyle(.secondary)
        case (.some, .none):
            EmptyView()
        }
    }

    @ViewBuilder private var marker: some View {
        switch task.key {
        case let .some(key):
            NextUpDoneButton(task: task, key: key)
        case .none:
            PendingMarker()
        }
    }

    private var excerptText: String? {
        task.notesExcerpt?.text(diagramWord: NotesCopy.diagram)
    }
}
