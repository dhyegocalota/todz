import SwiftUI
import TodzKit

private let doneSymbol = "checkmark"
private let collapsedSymbol = "chevron.down"
private let expandedSymbol = "chevron.up"

struct MenuBarDoneToday: View {
    let tasks: [BoardTask]
    let focus: FocusState<MenuBarFocus?>.Binding
    @Binding var isExpanded: Bool
    let navigate: (MenuBarDirection) -> Void
    @State private var isHovered = false

    var body: some View {
        VStack(alignment: .leading) {
            disclosure
            if isExpanded {
                ForEach(tasks, id: \.key) { task in
                    MenuBarRow(task: task, isUpNext: false, focus: focus, navigate: navigate)
                }
            }
        }
        .todzMotion(.disclosure, value: isExpanded)
    }

    private var disclosure: some View {
        Button {
            isExpanded.toggle()
        } label: {
            HStack {
                Image(systemName: doneSymbol)
                Text(MenuBarCopy.doneToday(count: tasks.count))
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
        .rowHighlight(isHovered: isHovered, isFocused: focus.wrappedValue == .doneToday)
        .padding(.horizontal)
        .focusable()
        .focused(focus, equals: .doneToday)
        .focusEffectDisabled()
        .onKeyPress(keys: [.space, .return]) { _ in
            isExpanded.toggle()
            return .handled
        }
        .onKeyPress(keys: [.upArrow, .downArrow]) { press in
            navigate(press.key == .upArrow ? .up : .down)
            return .handled
        }
        .accessibilityLabel(MenuBarCopy.doneToday(count: tasks.count))
        .accessibilityValue(isExpanded ? AccessibilityCopy.disclosureExpanded : AccessibilityCopy.disclosureCollapsed)
    }
}
