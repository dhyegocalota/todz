import SwiftUI

private let chipMinimumHeight: CGFloat = 28
private let chipHorizontalPadding: CGFloat = 10

struct ChipStyle: ViewModifier {
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .font(.callout)
            .padding(.horizontal, chipHorizontalPadding)
            .frame(minHeight: chipMinimumHeight)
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
