import SwiftUI
import TodzKit

struct NotchRoot: View {
    let model: NotchModel
    let appModel: AppModel
    let windowState: MainWindowState
    let content: AnyView
    let onInputHold: (Bool) -> Void
    var onContentHeight: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionOn
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        stageView
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .todzMotion(moment, value: model.stage)
            .todzMotion(moment, value: model.contentHeight)
            .todzMotion(.stageChange, value: model.showsEars)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        let isGlanceShown = model.stage == .collapsed && model.showsEars
        guard isGlanceShown, let left = appModel.todayHeadingCount else { return AccessibilityCopy.notchPopover }
        guard model.overdueCount > 0 else { return AccessibilityCopy.notchGlance(left: left) }
        return AccessibilityCopy.notchGlance(left: left, overdue: model.overdueCount)
    }

    @ViewBuilder private var stageView: some View {
        if let frames = model.displayFrames, let notchWidth = model.notchWidth {
            let size = frames.frame(of: model.stage).size
            let radii = NotchMetrics.radii(of: model.stage)
            let isExpanded = model.stage == .expanded
            ZStack(alignment: .top) {
                NotchShape(earRadius: radii.ear, bottomRadius: radii.bottom)
                    .fill(Color.black)
                    .overlay { outline(radii: radii) }
                    .shadow(color: .black.opacity(isExpanded ? NotchLayout.shadowOpacity : 0), radius: NotchLayout.shadowRadius, y: NotchLayout.shadowOffset)
                stageContent(frames: frames, notchWidth: notchWidth)
            }
            .frame(width: size.width, height: size.height, alignment: .top)
            .id(isReduceMotionOn ? model.stage : nil)
            .transition(.opacity)
        }
    }

    @ViewBuilder private func stageContent(frames: NotchFrames, notchWidth: CGFloat) -> some View {
        switch model.stage {
        case .collapsed:
            ears
        case .peek:
            NotchPeek(appModel: appModel, windowState: windowState, announcement: model.announcement, overdueCount: model.overdueCount, notchWidth: notchWidth, notchHeight: frames.collapsed.height, earRadius: NotchMetrics.radii(of: .peek).ear)
        case .expanded:
            content
                .frame(width: NotchLayout.contentWidth)
                .onGeometryChange(for: CGFloat.self, of: \.size.height) { height in
                    model.contentHeight = height
                    onContentHeight()
                }
                .environment(\.colorScheme, .dark)
                .padding(.top, frames.collapsed.height)
                .frame(maxHeight: .infinity, alignment: .top)
                .onPreferenceChange(NotchInputHold.self, perform: onInputHold)
                .transition(.opacity)
        }
    }

    @ViewBuilder private var ears: some View {
        if let ears = model.ears, let workspace = appModel.activeWorkspace {
            let day = MenuBarDay.today(of: workspace, appModel: appModel, windowState: windowState)
            NotchEarsView(ears: ears, day: day, countText: day.screen == .active ? MenuBarBadge.text(openCount: appModel.todayHeadingCount, isEnabled: true) : nil, overdueCount: model.overdueCount)
        }
    }

    @ViewBuilder private func outline(radii: NotchRadii) -> some View {
        let isOutlined = model.stage != .collapsed || model.showsEars
        if contrast == .increased, isOutlined {
            NotchShape(earRadius: radii.ear, bottomRadius: radii.bottom)
                .stroke(Color.white.opacity(NotchLayout.contrastStrokeOpacity), lineWidth: NotchLayout.contrastStrokeWidth)
        }
    }

    private var moment: MotionMoment {
        switch model.stage {
        case .collapsed: .notchClose
        case .peek: .notchPeek
        case .expanded: .notchOpen
        }
    }
}
