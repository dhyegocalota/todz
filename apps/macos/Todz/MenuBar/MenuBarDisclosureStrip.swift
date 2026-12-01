import SwiftUI
import TodzKit

private let collapsedSymbol = "chevron.down"
private let expandedSymbol = "chevron.up"

struct MenuBarDisclosureStrip: View {
    let symbol: String
    let title: String
    let target: MenuBarFocus
    @Binding var isExpanded: Bool
    let focus: FocusState<MenuBarFocus?>.Binding
    let navigate: (MenuBarDirection) -> Void
    @State private var isHovered = false

    var body: some View {
        Button {
            isExpanded.toggle()
        } label: {
            HStack {
                Image(systemName: symbol)
                Text(title)
                Spacer()
                Image(systemName: isExpanded ? expandedSymbol : collapsedSymbol)
            }
            .padding(.horizontal, ComfortMetrics.Spacing.medium)
            .frame(minHeight: ComfortMetrics.RowHeight.strip)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .font(.callout)
        .foregroundStyle(.secondary)
        .onHover { isHovered = $0 }
        .rowHighlight(isHovered: isHovered, isFocused: focus.wrappedValue == target)
        .padding(.horizontal)
        .focusable()
        .focused(focus, equals: target)
        .focusEffectDisabled()
        .onKeyPress(keys: [.space, .return]) { _ in
            isExpanded.toggle()
            return .handled
        }
        .onKeyPress(keys: [.upArrow, .downArrow]) { press in
            navigate(press.key == .upArrow ? .up : .down)
            return .handled
        }
        .accessibilityLabel(title)
        .accessibilityValue(isExpanded ? AccessibilityCopy.disclosureExpanded : AccessibilityCopy.disclosureCollapsed)
    }
}
