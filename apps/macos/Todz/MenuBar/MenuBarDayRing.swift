import SwiftUI
import TodzKit

private let checkLineWidth: CGFloat = 1.6
private let closedProgress = 1.0
private let ringStart = 0.0
private let quarterTurn = Angle.degrees(-90)

struct MenuBarDayRing: View {
    let progress: Double
    var diameter: CGFloat = MenuBarMetrics.dayRingDiameter
    var lineWidth: CGFloat = MenuBarMetrics.dayRingLineWidth
    var track: AnyShapeStyle = AnyShapeStyle(.fill.quaternary)
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionOn
    @State private var isBursting = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: ringStart, to: progress)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(quarterTurn)
                .transaction { if isReduceMotionOn { $0.animation = nil } }
            Circle()
                .fill(Color.accentColor)
                .opacity(isClosed ? 1 : 0)
            CheckmarkMark()
                .trim(from: ringStart, to: isClosed ? closedProgress : ringStart)
                .stroke(Color.white, style: StrokeStyle(lineWidth: checkLineWidth * diameter / MenuBarMetrics.dayRingDiameter, lineCap: .round, lineJoin: .round))
                .transaction { if isReduceMotionOn { $0.animation = nil } }
            if !isReduceMotionOn {
                SparkleBurst(isBursting: isBursting)
            }
        }
        .frame(width: diameter, height: diameter)
        .todzMotion(.ringFill, value: progress)
        .onChange(of: isClosed) { _, isNowClosed in isBursting = isNowClosed }
        .accessibilityHidden(true)
    }

    private var isClosed: Bool {
        progress >= closedProgress
    }
}
