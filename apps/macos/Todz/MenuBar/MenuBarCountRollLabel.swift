import SwiftUI
import TodzKit

struct MenuBarCountRollLabel: View, Equatable {
    let presentation: CountRollPresentation
    let opacity: Double
    let displayScale: CGFloat
    let overdue: OverdueDotStyle?

    var body: some View {
        Image(nsImage: MenuBarCountImage.renderRoll(presentation: presentation, opacity: opacity, displayScale: displayScale, overdue: overdue))
    }
}
