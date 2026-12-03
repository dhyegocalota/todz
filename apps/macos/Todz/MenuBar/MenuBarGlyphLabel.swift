import SwiftUI

struct MenuBarGlyphLabel: View, Equatable {
    let displayScale: CGFloat
    let overdue: OverdueDotStyle

    var body: some View {
        Image(nsImage: MenuBarCountImage.renderGlyph(displayScale: displayScale, overdue: overdue))
    }
}
