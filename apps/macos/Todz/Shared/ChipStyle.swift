import SwiftUI
import TodzKit

struct ChipStyle: ViewModifier {
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .font(.callout)
            .padding(.horizontal, ComfortMetrics.Spacing.medium)
            .frame(minHeight: ComfortMetrics.HitTarget.window)
            .background(isHovered ? AnyShapeStyle(.fill.tertiary) : AnyShapeStyle(.fill.quaternary), in: Capsule())
            .contentShape(Capsule())
            .onHover { isHovered = $0 }
            .todzMotion(.hover, value: isHovered)
    }
}

extension View {
    func chip() -> some View {
        modifier(ChipStyle())
    }
}
