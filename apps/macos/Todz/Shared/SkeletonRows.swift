import SwiftUI
import TodzKit

private let placeholderSymbol = "circle"

struct SkeletonRows: View {
    var hitTarget = ComfortMetrics.HitTarget.window
    var rowHeight = ComfortMetrics.RowHeight.windowRow

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            ForEach(MenuBarCopy.placeholderTitles, id: \.self) { title in
                HStack {
                    Image(systemName: placeholderSymbol)
                        .font(.title3)
                        .imageScale(.large)
                        .frame(width: hitTarget, height: hitTarget)
                    Text(title)
                        .font(.title3)
                }
                .padding(.horizontal, ComfortMetrics.Spacing.medium)
                .padding(.vertical, ComfortMetrics.Spacing.small)
                .frame(minHeight: rowHeight)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .redacted(reason: .placeholder)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(MainWindowCopy.loading)
    }
}
