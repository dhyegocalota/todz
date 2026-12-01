import SwiftUI

struct NotchShape: Shape {
    var earRadius: CGFloat
    var bottomRadius: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(earRadius, bottomRadius) }
        set {
            earRadius = newValue.first
            bottomRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.minX + earRadius, y: rect.minY + earRadius), control: CGPoint(x: rect.minX + earRadius, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + earRadius, y: rect.maxY - bottomRadius))
        path.addQuadCurve(to: CGPoint(x: rect.minX + earRadius + bottomRadius, y: rect.maxY), control: CGPoint(x: rect.minX + earRadius, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - earRadius - bottomRadius, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - earRadius, y: rect.maxY - bottomRadius), control: CGPoint(x: rect.maxX - earRadius, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - earRadius, y: rect.minY + earRadius))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.maxX - earRadius, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
