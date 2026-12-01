import SwiftUI

private let overdueSymbol = "exclamationmark.circle.fill"

struct WidgetOverdueLabel: View {
    let text: String

    var body: some View {
        Label(text, systemImage: overdueSymbol)
            .font(.callout)
            .foregroundStyle(.red)
            .lineLimit(1)
            .truncationMode(.tail)
    }
}
