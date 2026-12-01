import SwiftUI
import TodzKit

struct NotchRoot: View {
    let model: NotchModel
    let appModel: AppModel
    let windowState: MainWindowState
    let content: AnyView
    let onInputHold: (Bool) -> Void
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionOn
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        stageView
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .todzMotion(moment, value: model.stage)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(AccessibilityCopy.notchPopover)
    }

    @ViewBuilder private var stageView: some View {
        if let frames = model.frames {
            let size = frames.frame(of: model.stage).size
            let radii = NotchMetrics.radii(of: model.stage)
            let isExpanded = model.stage == .expanded
            ZStack(alignment: .top) {
                NotchShape(earRadius: radii.ear, bottomRadius: radii.bottom)
                    .fill(Color.black)
                    .overlay { outline(radii: radii) }
                    .shadow(color: .black.opacity(isExpanded ? NotchLayout.shadowOpacity : 0), radius: NotchLayout.shadowRadius, y: NotchLayout.shadowOffset)
                stageContent(frames: frames)
            }
            .frame(width: size.width, height: size.height, alignment: .top)
            .id(isReduceMotionOn ? model.stage : nil)
            .transition(.opacity)
        }
    }

    @ViewBuilder private func stageContent(frames: NotchFrames) -> some View {
        switch model.stage {
        case .collapsed:
            EmptyView()
        case .peek:
            NotchPeek(appModel: appModel, windowState: windowState, notchWidth: frames.collapsed.width, notchHeight: frames.collapsed.height)
        case .expanded:
            content
                .frame(width: NotchLayout.contentWidth)
                .environment(\.colorScheme, .dark)
                .padding(.top, frames.collapsed.height)
                .frame(maxHeight: .infinity, alignment: .top)
                .onPreferenceChange(NotchInputHold.self, perform: onInputHold)
                .transition(.opacity)
        }
    }

    @ViewBuilder private func outline(radii: NotchRadii) -> some View {
        if contrast == .increased, model.stage != .collapsed {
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
