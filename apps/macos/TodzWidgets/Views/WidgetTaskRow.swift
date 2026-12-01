import SwiftUI
import TodzKit

private let spokenSeparator = ", "

struct WidgetTaskRow: View {
    let task: WidgetSnapshotTask
    let key: TaskKey
    let showsTag: Bool
    let widgetDay: WidgetDay

    var body: some View {
        HStack {
            WidgetCheckbox(task: task, key: key)
                .widgetAccentable(task.isDone)
            Link(destination: WidgetLink.task(key).url(scheme: AppLinkScheme.required(bundle: .main))) {
                HStack {
                    Text(task.title)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? Color.secondary : Color.primary)
                    Spacer()
                    if let overdueText {
                        Text(overdueText)
                            .font(.callout)
                            .foregroundStyle(.red)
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
                            .foregroundStyle(.secondary)
                            .background(.fill.quaternary)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(task.title)
            .accessibilityValue(accessibilityValue)
            .accessibilityHint(AccessibilityCopy.rowOpensWindow)
        }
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
        return [state, overdueSpokenText, timeText, reminderText, tagText].compactMap(\.self).joined(separator: spokenSeparator)
    }
}
