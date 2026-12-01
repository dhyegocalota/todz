import SwiftUI

private let reminderSymbol = "bell.fill"

struct WidgetReminderGlyph: View {
    var body: some View {
        Image(systemName: reminderSymbol)
            .accessibilityLabel(ReminderChipCopy.reminderSet)
    }
}
