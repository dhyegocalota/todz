import SwiftUI
import TodzKit

struct TaskRowSubline: View {
    let details: TaskRowDetails
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack {
            if let projectTag = details.projectTag {
                Text(projectTag)
                    .background(.fill.quaternary)
            }
            if let phrase = details.phrase(today: model.today, wallTime: model.wallTime) {
                DueLabel(phrase: phrase)
            }
            if details.hasReminders {
                ReminderGlyph()
            }
            if let actor = details.actor {
                Text(actor)
            }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .truncationMode(.tail)
    }
}
