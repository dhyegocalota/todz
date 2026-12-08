import SwiftUI
import TodzKit

let menuBarGlyphName = "MenuBarGlyph"

struct MenuBarLabel: View {
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState
    @Environment(ProactiveGate.self) private var gate
    @Environment(DayTemperatureClock.self) private var dayTemperatureClock
    @Environment(RibbonCoordinator.self) private var ribbon
    @Environment(MenuBarRibbonStripCache.self) private var ribbonStrips
    @Environment(CountRollCoordinator.self) private var countRoll
    @Environment(ReminderAnnouncer.self) private var announcer
    @Environment(\.openWindow) private var openWindow
    @Environment(\.displayScale) private var displayScale
    @Environment(StatusBarAppearance.self) private var statusBarAppearance
    @AppStorage(MenuBarBadge.storageKey) private var isCountEnabled = MenuBarBadge.isEnabledByDefault
    @AppStorage(OverdueFlagPreference.isOnStorageKey) private var isOverdueFlagOn = OverdueFlagPreference.isOnByDefault
    @State private var isContrastIncreased = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast

    var body: some View {
        let openCount = model.todayHeadingCount
        let badgeText = MenuBarBadge.text(openCount: openCount, isEnabled: isCountEnabled)
        let countOpacity = DayTemperatureStep.countOpacity(
            step: dayTemperatureClock.step,
            isSettingOn: dayTemperatureClock.isOn,
            isQuiet: gate.isQuiet,
            isContrastIncreased: isContrastIncreased,
            openCount: openCount
        )
        let overdueCount = isOverdueFlagOn ? announcer.overdueCount : 0
        let overdueDot = overdueStyle(overdueCount: overdueCount)
        content(badgeText: badgeText, countOpacity: countOpacity, overdueDot: overdueDot)
            .accessibilityLabel(accessibilityLabel(badgeText: badgeText, openCount: openCount, overdueCount: overdueCount, presentation: ribbon.presentation))
            .task { await model.launch() }
            .onChange(of: overdueCount, initial: true) { statusBarAppearance.refresh() }
            .onChange(of: badgeText) { previous, next in
                countRoll.roll(from: previous, to: next)
                statusBarAppearance.refresh()
            }
            .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification)) { _ in
                isContrastIncreased = NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast
            }
            .onChange(of: windowState.waitingLink, initial: true) { _, link in
                guard let link else { return }
                windowState.follow(link, model: model)
                openWindow.mainWindow()
            }
            .onChange(of: windowState.waitingSignInLink, initial: true) { _, link in
                guard let link else { return }
                windowState.waitingSignInLink = nil
                openWindow.mainWindow()
                Task { await model.redeem(signInLink: link) }
            }
            .onChange(of: windowState.isMainWindowRequested) { _, isRequested in
                guard isRequested else { return }
                windowState.isMainWindowRequested = false
                NSApp.activateForAnOpeningWindow()
                openWindow.mainWindow()
            }
            .onChange(of: model.linkRevealCount) {
                windowState.isInspectorPresented = true
            }
    }

    @ViewBuilder
    private func content(badgeText: String?, countOpacity: Double, overdueDot: OverdueDotStyle?) -> some View {
        switch ribbon.presentation {
        case let presentation?:
            MenuBarRibbonLabel(presentation: presentation, displayScale: displayScale, isContrastIncreased: isContrastIncreased, strips: ribbonStrips)
                .equatable()
        case nil:
            countContent(badgeText: badgeText, countOpacity: countOpacity, overdueDot: overdueDot)
        }
    }

    @ViewBuilder
    private func countContent(badgeText: String?, countOpacity: Double, overdueDot: OverdueDotStyle?) -> some View {
        switch (badgeText, countRoll.presentation, overdueDot) {
        case let (_, rolling?, _):
            MenuBarCountRollLabel(presentation: rolling, opacity: countOpacity, displayScale: displayScale, overdue: overdueDot)
                .equatable()
        case let (badgeText?, nil, _):
            MenuBarCountLabel(badgeText: badgeText, opacity: countOpacity, displayScale: displayScale, overdue: overdueDot)
                .equatable()
        case let (nil, nil, overdueDot?):
            MenuBarGlyphLabel(displayScale: displayScale, overdue: overdueDot)
                .equatable()
        case (nil, nil, nil):
            Image(menuBarGlyphName)
        }
    }

    private func overdueStyle(overdueCount: Int) -> OverdueDotStyle? {
        guard overdueCount > 0, let appearance = statusBarAppearance.appearance else { return nil }
        return OverdueDotStyle(appearance: appearance, isContrastIncreased: isContrastIncreased)
    }

    private func accessibilityLabel(badgeText: String?, openCount: Int?, overdueCount: Int, presentation: RibbonPresentation?) -> String {
        if let presentation { return AccessibilityCopy.menuBarRibbon(presentation.content) }
        let isOverdueFlagged = overdueCount > 0
        guard badgeText != nil, let openCount else { return isOverdueFlagged ? AccessibilityCopy.menuBarOverdue(count: overdueCount) : MainWindowCopy.windowTitle }
        guard isOverdueFlagged else { return AccessibilityCopy.menuBarCount(count: openCount) }
        return AccessibilityCopy.menuBarCount(count: openCount, overdue: overdueCount)
    }
}
