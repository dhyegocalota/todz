import SwiftUI
import TodzKit

private let chevronSymbol = "chevron.down"

struct ChipLabel: View {
    let symbol: String
    let text: String

    var body: some View {
        HStack(spacing: ComfortMetrics.Spacing.extraSmall) {
            Image(systemName: symbol)
                .foregroundStyle(.secondary)
                .todzSymbolTransition()
            Text(text)
                .lineLimit(1)
                .todzMotion(.busySwap, value: text)
            Image(systemName: chevronSymbol)
                .imageScale(.small)
                .foregroundStyle(.secondary)
        }
        .todzMotion(.busySwap, value: symbol)
    }
}

extension View {
    func chipAvailability(_ reason: String?) -> some View {
        opacity(reason == nil ? FormMetrics.enabledOpacity : FormMetrics.disabledOpacity)
            .disabled(because: reason)
    }
}
