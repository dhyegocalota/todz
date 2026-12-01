import SwiftUI
import TodzKit

private let spokenSeparator = ", "
private let excerptSeparator = "  "

struct WidgetTaskRow: View {
    let task: WidgetSnapshotTask
    let key: TaskKey
    let showsTag: Bool
    let widgetDay: WidgetDay
    let minimumHeight: Double

    var body: some View {
        HStack(spacing: ComfortMetrics.Spacing.small) {
            WidgetCheckbox(task: task, key: key)
                .widgetAccentable(task.isDone)
            Link(destination: WidgetLink.task(key).url(scheme: AppLinkScheme.required(bundle: .main))) {
                HStack {
                    titleText
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .layoutPriority(1)
                    Spacer()
                    if let overdueText {
                        WidgetOverdueLabel(text: overdueText, showsText: task.dueTime != nil)
                    }
                    if let timeText {
                        Text(timeText)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    if showsReminder {
                        WidgetReminderGlyph()
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    if let tagText {
                        Text(tagText)
                            .font(.callout)
                            .foregroundStyle(Color.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(task.title)
            .accessibilityValue(accessibilityValue)
            .accessibilityHint(AccessibilityCopy.rowOpensWindow)
        }
        .frame(minHeight: minimumHeight)
    }

    private var titleText: Text {
        let title = Text(task.title)
            .font(.title3)
            .strikethrough(task.isDone)
            .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
        guard let excerptText else { return title }
        return title + Text(excerptSeparator + excerptText).font(.callout).foregroundStyle(Color.secondary)
    }

    private var excerptText: String? {
        guard !task.isDone else { return nil }
        return task.notesExcerpt?.text(diagramWord: NotesCopy.diagram)
    }

    private var isOpen: Bool {
        !task.isDone
    }

    private var overdueSpokenText: String? {
        let showsOverdue = isOpen && widgetDay.isOverdue(task)
        guard showsOverdue else { return nil }
        return widgetDay.dueText(of: task)
    }

    private var overdueText: String? {
        guard overdueSpokenText != nil, let dueTime = task.dueTime else { return overdueSpokenText }
        return DayFormat.time(dueTime)
    }

    private var timeText: String? {
        guard isOpen, overdueText == nil, let dueTime = task.dueTime else { return nil }
        return DayFormat.time(dueTime)
    }

    private var showsReminder: Bool {
        isOpen && task.hasReminders
    }

    private var tagText: String? {
        let showsProjectTag = showsTag && isOpen && overdueText == nil
        guard showsProjectTag else { return nil }
        return task.projectName
    }

    private var accessibilityValue: String {
        let state = task.isDone ? AccessibilityCopy.rowValueDone : AccessibilityCopy.rowValueOpen
        let reminderText = showsReminder ? ReminderChipCopy.reminderSet : nil
        return [state, excerptText, overdueSpokenText, timeText, reminderText, tagText].compactMap(\.self).joined(separator: spokenSeparator)
    }
}
