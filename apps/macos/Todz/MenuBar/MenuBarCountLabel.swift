import SwiftUI

struct MenuBarCountLabel: View, Equatable {
    let badgeText: String
    let opacity: Double
    let displayScale: CGFloat
    let overdue: OverdueDotStyle?

    var body: some View {
        Image(nsImage: MenuBarCountImage.render(badgeText: badgeText, opacity: opacity, displayScale: displayScale, overdue: overdue))
    }
}
