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

private struct OverdueDotBeside: ViewModifier {
    let isShown: Bool
    let isContrastIncreased: Bool
    @State private var contentSize = CGSize.zero

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGSize.self, of: \.size) { contentSize = $0 }
            .overlay(alignment: .topLeading) {
                if isShown {
                    OverdueDotMark(isContrastIncreased: isContrastIncreased)
                        .offset(x: OverdueDot.frame(besideContentOf: contentSize, isContrastIncreased: isContrastIncreased).minX)
                        .transition(.opacity)
                }
            }
            .todzMotion(.countChange, value: isShown)
    }
}

extension View {
    func overdueDotBesideTopTrailing(isShown: Bool, isContrastIncreased: Bool) -> some View {
        modifier(OverdueDotBeside(isShown: isShown, isContrastIncreased: isContrastIncreased))
    }
}
