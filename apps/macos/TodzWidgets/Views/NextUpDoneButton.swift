import SwiftUI
import TodzKit

private let openSymbol = "circle"

struct NextUpDoneButton: View {
    let task: WidgetSnapshotTask
    let key: TaskKey

    var body: some View {
        Button(intent: ToggleTaskIntent(key: key, state: .done)) {
            HStack(spacing: ComfortMetrics.Spacing.extraSmall) {
                Image(systemName: openSymbol)
                    .foregroundStyle(Color.accentColor)
                    .widgetAccentable()
                Text(MainWindowCopy.done)
                    .font(.callout)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, ComfortMetrics.Spacing.medium)
            .frame(height: ComfortMetrics.HitTarget.widget)
            .background(.fill.tertiary, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .invalidatableContent()
        .accessibilityLabel(AccessibilityCopy.checkboxOpen(title: task.title))
    }
}
