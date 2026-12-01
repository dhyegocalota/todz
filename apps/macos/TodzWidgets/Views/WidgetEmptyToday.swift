import SwiftUI

private let emptySymbol = "sun.max"

struct WidgetEmptyToday: View {
    var body: some View {
        VStack {
            Image(systemName: emptySymbol)
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .widgetAccentable()
            Text(WidgetCopy.clearDay)
                .font(.headline)
            Text(WidgetCopy.clearDayBody)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
