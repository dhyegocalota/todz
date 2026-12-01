import SwiftUI
import TodzKit

struct MenuBarHeaderButton: ViewModifier {
    let isPressed: Bool
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .foregroundStyle(isHovered ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
            .frame(width: ComfortMetrics.HitTarget.popoverHeaderButton, height: ComfortMetrics.HitTarget.popoverHeaderButton)
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .rowHighlight(isHovered: isHovered, isPressed: isPressed)
    }
}

struct MenuBarHeaderButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(MenuBarHeaderButton(isPressed: configuration.isPressed))
    }
}
