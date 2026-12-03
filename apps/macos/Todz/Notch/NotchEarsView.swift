import SwiftUI
import TodzKit

private let wideCountLength = 2

struct NotchEarsView: View {
    let ears: NotchEars
    let day: MenuBarDay
    let countText: String?
    let overdueCount: Int
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        ZStack(alignment: .topLeading) {
            MenuBarDayRing(progress: day.progress, diameter: NotchMetrics.earRingDiameter, lineWidth: NotchMetrics.earRingLineWidth, track: NotchLayout.ringTrack(isContrastIncreased: contrast == .increased))
                .position(x: ears.ring.midX, y: ears.ring.midY)
            if let countText {
                count(countText)
                    .position(x: ears.count.midX, y: ears.count.midY)
            }
        }
        .foregroundStyle(.white)
        .environment(\.layoutDirection, .leftToRight)
        .transition(.opacity)
    }

    private func count(_ text: String) -> some View {
        let isContrastIncreased = contrast == .increased
        let isDotShown = overdueCount > 0
        let dotWidth = isContrastIncreased ? OverdueDot.contrastDiameter : OverdueDot.diameter
        return Text(text)
            .font((text.count > wideCountLength ? Font.footnote : Font.callout).weight(.semibold))
            .monospacedDigit()
            .overdueDotBesideTopTrailing(isShown: isDotShown, isContrastIncreased: isContrastIncreased)
            .offset(x: isDotShown ? -(dotWidth + OverdueDot.gap) / 2 : 0)
            .todzMotion(.countChange, value: text)
    }
}
