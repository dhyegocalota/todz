import SwiftUI
import TodzKit

private let minimumHeight: CGFloat = 28
private let horizontalPadding: CGFloat = 10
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
            .padding(.horizontal, horizontalPadding)
            .frame(minHeight: minimumHeight)
            .background(fill, in: Capsule())
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? pressedScale : restingScale)
            .onHover { isHovered = $0 }
            .todzMotion(.hover, value: isHovered)
            .todzMotion(.press, value: configuration.isPressed)
    }

    private var fill: AnyShapeStyle {
        guard !configuration.isPressed else { return AnyShapeStyle(.fill.secondary) }
        guard isHovered else { return AnyShapeStyle(Color.clear) }
        return AnyShapeStyle(.fill.tertiary)
    }
}
