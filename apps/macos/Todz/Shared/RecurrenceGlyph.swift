import SwiftUI
import TodzKit

private let glyphSymbol = "repeat"

struct RecurrenceGlyph: View {
    let recurrence: TaskRecurrence

    var body: some View {
        Image(systemName: glyphSymbol)
            .foregroundStyle(.secondary)
            .help(RecurrenceCopy.summary(of: recurrence))
            .accessibilityHidden(true)
    }
}
