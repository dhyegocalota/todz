import AppKit
import SwiftUI
import TodzKit

@MainActor final class NotchController {
    private let preference: NotchPreference
    private let appModel: AppModel
    private let windowState: MainWindowState
    private let menuBarPanel: MenuBarPanel
    private let contentPanel: MenuBarPanel
    private let pause: (Duration) async throws -> Void
    private let model: NotchModel
    private let makeContent: (MenuBarPanel) -> AnyView
    private var presence = NotchPresence()
    private var panel: NotchPanel?
    private var hostingView: NotchHostingView?
    private var timerTask: Task<Void, Never>?
    private var settleTask: Task<Void, Never>?
    private var dayReaction: Task<Void, Never>?
    private var observations: [(center: NotificationCenter, token: any NSObjectProtocol)] = []
    private var eventMonitors: [Any] = []

    init(
        preference: NotchPreference,
        appModel: AppModel,
        windowState: MainWindowState,
        menuBarPanel: MenuBarPanel,
        pause: @escaping (Duration) async throws -> Void,
        overdueCount: @escaping () -> Int,
        makeContent: @escaping (MenuBarPanel) -> AnyView
    ) {
        model = NotchModel(overdueCount: overdueCount)
        self.preference = preference
        self.appModel = appModel
        self.windowState = windowState
        self.menuBarPanel = menuBarPanel
        self.pause = pause
        self.makeContent = makeContent
        contentPanel = MenuBarPanel()
        contentPanel.closeHandler = { [weak self] in self?.send(.closeRequested) }
    }

    func start() {
        let center = NotificationCenter.default
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        let refreshNames: [(NotificationCenter, Notification.Name)] = [
            (center, NSApplication.didChangeScreenParametersNotification),
            (center, UserDefaults.didChangeNotification),
            (workspaceCenter, NSWorkspace.activeSpaceDidChangeNotification),
            (workspaceCenter, NSWorkspace.didActivateApplicationNotification),
        ]
        observations = refreshNames.map { observationCenter, name in
            (observationCenter, observationCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            })
        }
        observations.append((center, center.addObserver(forName: MenuBarPanel.didOpenNotification, object: menuBarPanel, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.send(.closeRequested) }
        }))
        observeDay()
        refresh()
    }

    func refresh() {
        let screens = NSScreen.screens.map(NotchScreen.init(screen:))
        let notchScreen = NotchMetrics.notchScreen(among: screens)
        let isShown = NotchVisibility.isShown(isOn: preference.isOn, screen: notchScreen, windowFrames: NotchWindowFrames.onScreen())
        guard isShown, let notchScreen, let plainFrames = NotchMetrics.frames(for: notchScreen) else { return remove() }
        let showsEars = preference.showsEars && hasEarsContent
        guard let frames = NotchMetrics.frames(for: notchScreen, showsEars: showsEars) else { return remove() }
        let ears = showsEars ? NotchMetrics.ears(in: notchScreen, isRightToLeft: Localized.language.isRightToLeft) : nil
        install(frames: frames, ears: ears, notchWidth: plainFrames.collapsed.width)
    }

    private var hasEarsContent: Bool {
        guard let workspace = appModel.activeWorkspace else { return false }
        let screen = MenuBarDay.today(of: workspace, appModel: appModel, windowState: windowState).screen
        return screen == .active || screen == .allDone
    }

    private func observeDay() {
        withObservationTracking {
            _ = hasEarsContent
        } onChange: { [weak self] in
            MainActor.assumeIsolated {
                self?.dayReaction = Task { [weak self] in
                    self?.refresh()
                    self?.observeDay()
                }
            }
        }
    }

    private func install(frames: NotchFrames, ears: NotchEars?, notchWidth: CGFloat) {
        if model.frames != frames { model.frames = frames }
        if model.ears != ears { model.ears = ears }
        if model.notchWidth != notchWidth { model.notchWidth = notchWidth }
        let notchPanel = panel ?? makePanel()
        place(notchPanel, stage: presence.stage)
        notchPanel.orderFrontRegardless()
        startMonitors()
        syncPointer()
    }

    private func remove() {
        guard let panel else { return }
        _ = presence.apply(.hidden)
        timerTask?.cancel()
        settleTask?.cancel()
        eventMonitors.forEach(NSEvent.removeMonitor)
        eventMonitors = []
        model.stage = .collapsed
        panel.orderOut(nil)
        self.panel = nil
        hostingView = nil
    }

    private func makePanel() -> NotchPanel {
        let notchPanel = NotchPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        let view = NotchHostingView(rootView: NotchRoot(model: model, appModel: appModel, windowState: windowState, content: makeContent(contentPanel), onInputHold: { [weak self] in self?.send(.inputHoldChanged(isHeld: $0)) }, onContentHeight: { [weak self] in self?.contentHeightChanged() }))
        view.onPointer = { [weak self] isInside in self?.send(isInside ? .pointerEntered : .pointerExited) }
        notchPanel.contentView = view
        notchPanel.isOpaque = false
        notchPanel.backgroundColor = .clear
        notchPanel.hasShadow = false
        notchPanel.level = NotchLayout.panelLevel
        notchPanel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        notchPanel.hidesOnDeactivate = false
        notchPanel.onEscape = { [weak self] in self?.send(.escapePressed) }
        panel = notchPanel
        hostingView = view
        return notchPanel
    }

    private func place(_ notchPanel: NotchPanel, stage: NotchStage) {
        guard let frames = model.displayFrames else { return }
        notchPanel.setFrame(NotchLayout.panelFrame(of: stage, in: frames), display: true)
        hostingView?.shapeSize = frames.frame(of: stage).size
    }

    private func startMonitors() {
        guard eventMonitors.isEmpty else { return }
        let mouseDowns: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown]
        let local = NSEvent.addLocalMonitorForEvents(matching: mouseDowns) { [weak self] event in
            MainActor.assumeIsolated { self?.mouseDown(in: event.window) }
            return event
        }
        let global = NSEvent.addGlobalMonitorForEvents(matching: mouseDowns) { [weak self] _ in
            MainActor.assumeIsolated { self?.mouseDown(in: nil) }
        }
        eventMonitors = [local, global].compactMap { $0 }
    }

    private func mouseDown(in window: NSWindow?) {
        send(window === panel ? .clickedInside : .clickedOutside)
    }

    private func syncPointer() {
        guard let frames = model.displayFrames else { return }
        let isInside = frames.frame(of: presence.stage).contains(NSEvent.mouseLocation)
        guard isInside != presence.isPointerInside else { return }
        send(isInside ? .pointerEntered : .pointerExited)
    }

    func announce(_ announcement: NotchAnnouncement) {
        guard panel != nil, !menuBarPanel.isShown else { return }
        model.announcement = announcement
        send(.announcementArrived)
    }

    private func send(_ event: NotchEvent) {
        guard let panel else { return }
        let previous = presence.stage
        let wasKey = presence.isKey
        run(presence.apply(event))
        if !presence.isAnnouncing { model.announcement = nil }
        renderStage(previous: previous, panel: panel)
        renderKey(wasKey: wasKey, panel: panel)
    }

    private func run(_ plan: NotchTimerPlan) {
        switch plan {
        case .keep: return
        case .cancel: timerTask?.cancel()
        case let .start(timer): start(timer)
        }
    }

    private func start(_ timer: NotchTimer) {
        timerTask?.cancel()
        timerTask = Task {
            try? await pause(.milliseconds(timer.delayMilliseconds))
            guard !Task.isCancelled else { return }
            send(.timerElapsed(timer))
        }
    }

    private func renderStage(previous: NotchStage, panel: NotchPanel) {
        let stage = presence.stage
        guard stage != previous else { return }
        settleTask?.cancel()
        let isGrowing = stage == .expanded || previous == .collapsed
        if isGrowing { place(panel, stage: stage) }
        model.stage = stage
        if !isGrowing { settleAfterTheAnimation(panel, stage: stage) }
        if stage == .expanded { menuBarPanel.close() }
        syncPointer()
    }

    private func contentHeightChanged() {
        guard let panel, presence.stage == .expanded, let frames = model.displayFrames else { return }
        let isGrowing = frames.expanded.height > panel.frame.height - NotchLayout.shadowBleed
        settleTask?.cancel()
        guard isGrowing else { return settleAfterTheAnimation(panel, stage: .expanded) }
        place(panel, stage: .expanded)
    }

    private func settleAfterTheAnimation(_ panel: NotchPanel, stage: NotchStage) {
        settleTask = Task {
            try? await pause(.milliseconds(MotionTiming.ceilingMilliseconds))
            guard !Task.isCancelled else { return }
            place(panel, stage: stage)
        }
    }

    private func renderKey(wasKey: Bool, panel: NotchPanel) {
        guard presence.isKey != wasKey else { return }
        panel.isKeyAllowed = presence.isKey
        guard presence.isKey else {
            panel.orderOut(nil)
            panel.orderFrontRegardless()
            return
        }
        panel.makeKey()
    }
}
