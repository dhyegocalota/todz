import SwiftUI
import TodzKit

private let currentSymbol = "checkmark"

struct DuePresetRow: View {
    let title: String
    let detail: String
    let isCurrent: Bool
    let isMarked: Bool
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Text(detail)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                Image(systemName: currentSymbol)
                    .foregroundStyle(.tint)
                    .opacity(isMarked ? 1 : 0)
            }
            .padding(.horizontal, ComfortMetrics.Spacing.small)
            .frame(minHeight: ComfortMetrics.HitTarget.window)
            .contentShape(Rectangle())
            .rowHighlight(isHovered: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .disabled(isCurrent)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(detail)
        .accessibilityAddTraits(isMarked ? [.isButton, .isSelected] : .isButton)
    }
}
