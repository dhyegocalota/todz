import SwiftUI
import TodzKit

struct DueLabel: View {
    let phrase: DuePhrase

    var body: some View {
        Text(TaskRowCopy.due(phrase))
            .foregroundStyle(phrase.isOverdue ? AnyShapeStyle(Color.red) : AnyShapeStyle(.foreground))
    }
}
