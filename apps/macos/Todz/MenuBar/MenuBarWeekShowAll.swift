import SwiftUI
import TodzKit

private let showAllSymbol = "arrow.up.right"

struct MenuBarWeekShowAll: View {
    let focus: FocusState<MenuBarFocus?>.Binding
    let navigate: (MenuBarDirection) -> Void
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
        .rowHighlight(isHovered: isHovered, isFocused: focus.wrappedValue == .weekShowAll)
        .padding(.horizontal)
        .focusable()
        .focused(focus, equals: .weekShowAll)
        .focusEffectDisabled()
        .onKeyPress(.return) {
            showUpcoming()
            return .handled
        }
        .onKeyPress(keys: [.upArrow, .downArrow]) { press in
            navigate(press.key == .upArrow ? .up : .down)
            return .handled
        }
    }

    private func showUpcoming() {
        model.selectedItem = .upcoming
        panel.openMainWindow(openWindow)
    }
}
