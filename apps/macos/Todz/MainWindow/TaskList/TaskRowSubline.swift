import SwiftUI
import TodzKit

private let partSeparator = "·"

private enum SublinePart: Hashable {
    case projectTag(String)
    case due(DuePhrase)
    case reminder
    case actor(String)
}

struct TaskRowSubline: View {
    let details: TaskRowDetails
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: ComfortMetrics.Spacing.extraSmall) {
            ForEach(Array(parts.enumerated()), id: \.element) { index, part in
                if index > 0 {
                    Text(partSeparator)
                }
                view(of: part)
            }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .truncationMode(.tail)
    }

    @ViewBuilder private func view(of part: SublinePart) -> some View {
        switch part {
        case let .projectTag(tag): Text(tag)
        case let .due(phrase): DueLabel(phrase: phrase)
        case .reminder: ReminderGlyph()
        case let .actor(actor): Text(actor)
        }
    }

    private var parts: [SublinePart] {
        let duePart = details.phrase(today: model.today, wallTime: model.wallTime).map(SublinePart.due)
        let reminderPart: SublinePart? = details.hasReminders ? .reminder : nil
        return [details.projectTag.map(SublinePart.projectTag), duePart, reminderPart, details.actor.map(SublinePart.actor)].compactMap(\.self)
    }
}
