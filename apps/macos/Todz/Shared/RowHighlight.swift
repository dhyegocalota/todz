import SwiftUI
import TodzKit

struct RowHighlight: ViewModifier {
    let isHovered: Bool
    let isPressed: Bool
    let isFocused: Bool
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .background(fill, in: shape)
            .overlay { shape.strokeBorder(Color.accentColor, lineWidth: ringWidth).opacity(isFocused ? 1 : 0) }
            .todzMotion(.focus, value: isFocused)
            .todzMotion(.hover, value: isHovered)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: ComfortMetrics.Radius.row, style: .continuous)
    }

    private var isIncreasedContrast: Bool {
        contrast == .increased
    }

    private var ringWidth: CGFloat {
        guard isIncreasedContrast else { return FormMetrics.focusRingWidth }
        return FormMetrics.focusRingWidth + FormMetrics.increasedContrastRingWidth
    }

    private var fill: AnyShapeStyle {
        guard !isPressed else { return AnyShapeStyle(.fill.secondary) }
        guard isHovered else { return AnyShapeStyle(Color.clear) }
        return isIncreasedContrast ? AnyShapeStyle(.fill.secondary) : AnyShapeStyle(.fill.tertiary)
    }
}

extension View {
    func rowHighlight(isHovered: Bool, isPressed: Bool = false, isFocused: Bool = false) -> some View {
        modifier(RowHighlight(isHovered: isHovered, isPressed: isPressed, isFocused: isFocused))
    }
}
