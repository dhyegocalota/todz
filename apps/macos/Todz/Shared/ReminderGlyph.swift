import SwiftUI

private let reminderSymbol = "bell.fill"

struct ReminderGlyph: View {
    var body: some View {
        Image(systemName: reminderSymbol)
            .accessibilityLabel(ReminderChipCopy.reminderSet)
    }
}
