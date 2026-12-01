import SwiftUI
import TodzKit

private let allDoneSymbol = "checkmark.circle.fill"

struct MenuBarAllDone: View {
    var body: some View {
        HStack {
            Image(systemName: allDoneSymbol)
                .font(.title)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(MenuBarCopy.allDoneTitle)
                    .font(.title3.weight(.semibold))
                Text(MenuBarCopy.allDoneBody)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: ComfortMetrics.Radius.card, style: .continuous))
        .padding(.horizontal)
        .padding(.bottom)
        .accessibilityElement(children: .combine)
    }
}
