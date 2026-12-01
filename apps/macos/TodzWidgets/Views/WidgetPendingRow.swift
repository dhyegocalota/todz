import SwiftUI
import TodzKit

struct WidgetPendingRow: View {
    let task: WidgetSnapshotTask
    let minimumHeight: Double

    var body: some View {
        HStack(spacing: ComfortMetrics.Spacing.small) {
            PendingMarker()
                .font(.title3)
                .frame(width: ComfortMetrics.HitTarget.widget, height: ComfortMetrics.HitTarget.widget)
            Text(task.title)
                .font(.title3)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer()
        }
        .frame(minHeight: minimumHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(task.title)
        .accessibilityValue(TaskRowCopy.pending)
    }
}
