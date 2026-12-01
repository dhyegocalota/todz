import SwiftUI

private let chipHitTarget: CGFloat = 28
private let chipGlyphSpacing: CGFloat = 4
private let chipHorizontalPadding: CGFloat = 12

extension EnvironmentValues {
    @Entry var isChipHovered = false
}

struct ChipSurface<Content: View>: View {
    var isPressed = false
    @ViewBuilder let content: Content
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @State private var isHovered = false

    var body: some View {
        content
            .padding(.horizontal, chipHorizontalPadding)
            .frame(minHeight: chipHitTarget)
            .background(fill, in: Capsule())
            .contentShape(Capsule())
            .environment(\.isChipHovered, isHovered)
            .onHover { isHovered = $0 }
            .todzMotion(.hover, value: isHovered)
            .todzMotion(.press, value: isPressed)
            .opacity(isEnabled ? FormMetrics.enabledOpacity : FormMetrics.disabledOpacity)
    }

    private var fill: AnyShapeStyle {
        guard isEnabled else { return AnyShapeStyle(.fill.quaternary) }
        guard !isPressed else { return AnyShapeStyle(.fill.secondary) }
        guard isHovered else { return AnyShapeStyle(.fill.quaternary) }
        return colorSchemeContrast == .increased ? AnyShapeStyle(.fill.secondary) : AnyShapeStyle(.fill.tertiary)
    }
}

struct ChipContent: View {
    let symbol: String
    let text: String
    @Environment(\.isChipHovered) private var isHovered

    var body: some View {
        HStack(spacing: chipGlyphSpacing) {
            Image(systemName: symbol)
                .foregroundStyle(isHovered ? AnyShapeStyle(.primary) : AnyShapeStyle(.secondary))
                .todzSymbolTransition()
            Text(text)
                .font(.callout)
                .lineLimit(1)
                .todzMotion(.busySwap, value: text)
        }
        .todzMotion(.busySwap, value: symbol)
    }
}

struct ChipButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        ChipSurface(isPressed: configuration.isPressed) { configuration.label }
    }
}

extension ButtonStyle where Self == ChipButtonStyle {
    static var chip: ChipButtonStyle { ChipButtonStyle() }
}
