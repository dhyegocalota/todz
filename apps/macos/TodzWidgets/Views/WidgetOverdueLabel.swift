import SwiftUI

private let overdueSymbol = "exclamationmark.circle.fill"

struct WidgetOverdueLabel: View {
    let text: String
    var lineLimit = 1
    var showsText = true

    var body: some View {
        if showsText {
            Label(text, systemImage: overdueSymbol)
                .font(.callout)
                .foregroundStyle(.red)
                .lineLimit(lineLimit)
                .truncationMode(.tail)
        }
        if !showsText {
            Image(systemName: overdueSymbol)
                .font(.callout)
                .foregroundStyle(.red)
                .accessibilityLabel(text)
        }
    }
}
