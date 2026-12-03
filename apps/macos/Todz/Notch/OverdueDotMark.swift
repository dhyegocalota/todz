import SwiftUI
import TodzKit

struct OverdueDotMark: View {
    let isContrastIncreased: Bool

    var body: some View {
        let diameter = isContrastIncreased ? OverdueDot.contrastDiameter : OverdueDot.diameter
        Circle()
            .fill(Color(nsColor: OverdueDot.color(isDark: true, isContrastIncreased: isContrastIncreased)))
            .overlay {
                if isContrastIncreased {
                    Circle().stroke(Color.white, lineWidth: OverdueDot.ringWidth)
                }
            }
            .frame(width: diameter, height: diameter)
    }
}

extension View {
    func overdueDotBesideTopTrailing(isShown: Bool, isContrastIncreased: Bool) -> some View {
        overlay(alignment: .topTrailing) {
            if isShown {
                OverdueDotMark(isContrastIncreased: isContrastIncreased)
                    .alignmentGuide(.trailing) { $0[.leading] - OverdueDot.gap }
                    .transition(.opacity)
            }
        }
        .todzMotion(.countChange, value: isShown)
    }
}
