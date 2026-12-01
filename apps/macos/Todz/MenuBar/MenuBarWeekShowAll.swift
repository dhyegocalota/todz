import SwiftUI
import TodzKit

private let showAllSymbol = "arrow.up.right"

struct MenuBarWeekShowAll: View {
    @Environment(AppModel.self) private var model
    @Environment(MenuBarPanel.self) private var panel
    @Environment(\.openWindow) private var openWindow
    @State private var isHovered = false

    var body: some View {
        Button(action: showUpcoming) {
            HStack {
                Text(MenuBarCopy.showAllInTodz)
                Spacer()
                Image(systemName: showAllSymbol)
            }
            .padding(.horizontal, ComfortMetrics.Spacing.medium)
            .frame(minHeight: ComfortMetrics.RowHeight.strip)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .font(.callout)
        .foregroundStyle(.secondary)
        .onHover { isHovered = $0 }
        .rowHighlight(isHovered: isHovered)
        .padding(.horizontal)
    }

    private func showUpcoming() {
        model.selectedItem = .upcoming
        panel.openMainWindow(openWindow)
    }
}
