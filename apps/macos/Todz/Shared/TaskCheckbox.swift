import SwiftUI
import TodzKit

private let openSymbol = "circle"
private let checkLineWidth: CGFloat = 2
private let ghostCheckOpacity = 0.35

struct TaskCheckbox: View {
    let task: BoardTask
    let item: SidebarItem
    var hitTarget = ComfortMetrics.HitTarget.window
    var symbolFont = Font.title3
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionOn
    @State private var isHovered = false

    var body: some View {
        Button {
            windowState.toggleDone(task: task.key, item: item, model: model)
        } label: {
            Image(systemName: openSymbol)
                .font(symbolFont)
                .imageScale(.large)
                .foregroundStyle(isHovered ? Color.accentColor : Color.secondary)
                .opacity(task.isDone ? 0 : 1)
                .background {
                    Circle()
                        .fill(Color.accentColor)
                        .opacity(task.isDone ? 1 : 0)
                }
                .overlay {
                    CheckmarkMark()
                        .stroke(Color.accentColor, style: StrokeStyle(lineWidth: checkLineWidth, lineCap: .round, lineJoin: .round))
                        .opacity(isHovered && !task.isDone ? ghostCheckOpacity : 0)
                }
                .overlay {
                    CheckmarkMark()
                        .trim(from: 0, to: task.isDone ? 1 : 0)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: checkLineWidth, lineCap: .round, lineJoin: .round))
                        .transaction { if isReduceMotionOn { $0.animation = nil } }
                        .opacity(task.isDone ? 1 : 0)
                }
                .overlay {
                    if !isReduceMotionOn {
                        SparkleBurst(isBursting: task.isDone)
                    }
                }
                .todzMotion(.complete, value: task.isDone)
                .todzMotion(.hover, value: isHovered)
                .frame(width: hitTarget, height: hitTarget)
                .contentShape(Circle())
        }
        .buttonStyle(.todzPress)
        .onHover { isHovered = $0 }
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isToggle)
    }

    private var accessibilityLabel: String {
        guard task.isDone else { return AccessibilityCopy.checkboxOpen(title: task.task.title) }
        return AccessibilityCopy.checkboxDone(title: task.task.title)
    }
}
