import SwiftUI
import TodzKit

private let partSeparator = "·"

private enum SublinePart: Hashable {
    case projectTag(String)
    case dueDate(CalendarDate)
    case actor(String)
}

struct TaskRowSubline: View {
    let details: TaskRowDetails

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
        case let .dueDate(dueDate): DueLabel(dueDate: dueDate)
        case let .actor(actor): Text(actor)
        }
    }

    private var parts: [SublinePart] {
        [details.projectTag.map(SublinePart.projectTag), details.dueDate.map(SublinePart.dueDate), details.actor.map(SublinePart.actor)].compactMap(\.self)
    }
}
