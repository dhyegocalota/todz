import SwiftUI
import TodzKit

struct NotchEarsView: View {
    let ears: NotchEars
    let day: MenuBarDay
    let countText: String?
    let overdueCount: Int
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        ZStack(alignment: .topLeading) {
            MenuBarDayRing(progress: day.progress, diameter: NotchMetrics.earRingDiameter, lineWidth: NotchMetrics.earRingLineWidth)
                .position(x: ears.ring.midX, y: ears.ring.midY)
            if let countText {
                Text(countText)
                    .font(.callout.weight(.semibold))
                    .monospacedDigit()
                    .overdueDotBesideTopTrailing(isShown: overdueCount > 0, isContrastIncreased: contrast == .increased)
                    .todzMotion(.countChange, value: countText)
                    .position(x: ears.count.midX, y: ears.count.midY)
            }
        }
        .foregroundStyle(.white)
        .environment(\.layoutDirection, .leftToRight)
        .transition(.opacity)
    }
}
