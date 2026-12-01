import SwiftUI
import TodzKit

private let overdueSymbol = "exclamationmark.circle.fill"
private let tagSeparator = " · "
private let spokenSeparator = ", "

struct MenuBarRowMetaLine: View {
    let meta: MenuBarRowMeta

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack { parts }
            VStack(alignment: .leading) { parts }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .truncationMode(.tail)
    }

    @ViewBuilder private var parts: some View {
        if let tag = meta.tag {
            Text(tag)
        }
        if let due = meta.due {
            dueLabel(due)
        }
        if meta.hasReminders {
            ReminderGlyph()
        }
    }

    @ViewBuilder private func dueLabel(_ due: DuePhrase) -> some View {
        if due.isOverdue {
            Label(TaskRowCopy.due(due), systemImage: overdueSymbol)
                .foregroundStyle(.red)
        }
        if !due.isOverdue {
            Text(TaskRowCopy.due(due))
        }
    }
}

extension MenuBarRowMeta {
    var tag: String? {
        let parts = [workspaceName, projectName].compactMap(\.self)
        guard !parts.isEmpty else { return nil }
        return parts.joined(separator: tagSeparator)
    }

    @MainActor func spokenValue(state: String) -> String {
        let dueText = due.map(TaskRowCopy.due)
        let reminderText = hasReminders ? ReminderChipCopy.reminderSet : nil
        let agentLine = agentName.map { TaskRowCopy.via(client: $0) }
        return [state, tag, dueText, reminderText, agentLine].compactMap(\.self).joined(separator: spokenSeparator)
    }
}
