import SwiftUI
import TodzKit

private let pressedScale: CGFloat = 0.97
private let restingScale: CGFloat = 1

struct TaskActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        TaskActionLabel(configuration: configuration)
    }
}

private struct TaskActionLabel: View {
    let configuration: ButtonStyleConfiguration
    @State private var isHovered = false

    var body: some View {
        configuration.label
            .font(.callout)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(isHovered ? Color.primary : Color.secondary)
            .padding(.horizontal, ComfortMetrics.Spacing.small)
            .frame(minHeight: ComfortMetrics.HitTarget.window)
            .rowHighlight(isHovered: isHovered, isPressed: configuration.isPressed)
            .contentShape(.rect)
            .scaleEffect(configuration.isPressed ? pressedScale : restingScale)
            .onHover { isHovered = $0 }
            .todzMotion(.press, value: configuration.isPressed)
    }
}
