import AppIntents
import AppKit
import TodzKit
import WidgetKit

private let cacheFolderName = "Cache"

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    let preferenceKeeper = PreferenceKeeper(archives: AppConfiguration.preferenceArchives)
    let model = AppModel(
        defaultURL: AppConfiguration.defaultURL,
        preference: ServerPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain),
        connect: { ServerConnection(service: OwnerAPI(baseURL: $0.url, appVersion: AppConfiguration.appVersion, language: { Localized.language }), signals: SocketChangeSignals(baseURL: $0.url, appVersion: AppConfiguration.appVersion, language: { Localized.language })) },
        probe: { await OwnerAPI(baseURL: $0.url, appVersion: AppConfiguration.appVersion, language: { Localized.language }, transport: OwnerAPI.probeTransport).probe(typedAddress: $0) },
        appVersion: AppConfiguration.appVersion,
        linkScheme: AppConfiguration.linkScheme,
        vault: FileSessionVault(folder: AppConfiguration.sessionFolder),
        pendingLinks: FilePendingLinkVault(folder: AppConfiguration.sessionFolder),
        store: FileSyncStore(folder: AppConfiguration.sessionFolder.appending(path: cacheFolderName)),
        breadcrumbs: AppConfiguration.launchBreadcrumbs,
        cacheScheduler: .background,
        workspaceLock: WorkspaceLock(preference: WorkspaceLockPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain), authenticator: MacOwnerAuthenticator()),
        destinationMemory: AddDestinationMemory(defaults: Localized.groupDefaults),
        widgetStore: AppConfiguration.widgetStore,
        reloadWidgets: { WidgetCenter.shared.reloadAllTimelines() },
        timeZone: .autoupdatingCurrent,
        pause: { try await Task.sleep(for: $0) }
    )
    let languageModel = LanguageModel(
        languagePreference: LanguagePreference(defaults: Localized.groupDefaults),
        appearancePreference: AppearancePreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain),
        reloadWidgets: { WidgetCenter.shared.reloadAllTimelines() }
    )
    let windowState = MainWindowState()
    let updater = AppUpdater(bundle: .main)
    let applicationsMoveOffer = ApplicationsMoveOffer(bundle: .main)
    let panel = MenuBarPanel()
    private(set) lazy var statusBarAppearance = StatusBarAppearance(findButton: { [panel] in panel.statusItemButton })
    let gate: ProactiveGate
    var dayChangeObservation: (any NSObjectProtocol)?
    var dayTemperatureObservation: (any NSObjectProtocol)?
    var quietGateReaction: Task<Void, Never>?
    var windowObservations: [any NSObjectProtocol] = []
    private var launchSurfaceStart = LaunchSurfaceStart.now
    private var engagementObservation: (any NSObjectProtocol)?
    private var isAwaitingEngagement = false
    private var launchReading: Task<Void, Never>?
    let usageSharingPreference = UsageSharingPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain)
    let usageSharing = UsageSharing(defaults: .standard, domainName: AppConfiguration.defaultsDomain, timeZone: .gmt)
    let dayTemperaturePreference = DayTemperaturePreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain)
    let menuBarOnlyPreference = MenuBarOnlyPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain)
    let respectFocusPreference = RespectFocusPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain)
    private(set) lazy var focusSwitch = makeFocusSwitch()
    private(set) lazy var dayClose = DayCloseCoordinator(
        gate: gate,
        preference: DayClosePreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain),
        timeZone: model.timeZone,
        openCount: { [model] in model.todayHeadingCount },
        isScreenLocked: { ScreenLock.isLocked },
        isPopoverVisible: { [panel] in panel.isShown },
        openPopover: { [panel] in await panel.open() },
        closePopover: { [panel] in panel.close() }
    )
    private(set) lazy var workspaceShortcuts = WorkspaceShortcutController(
        model: model,
        preference: WorkspaceShortcutsPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain),
        onUsed: { [usageSharing] in usageSharing.record(.shortcutUsed, at: Date()) }
    )
    private lazy var dayCloseScheduler = DayCloseScheduler(coordinator: dayClose)
    private lazy var menuBarItemNotice = MenuBarItemNotice(gate: gate)
    private lazy var workspaceLockMonitor = WorkspaceLockMonitor(model: model)
    private(set) lazy var dayTemperatureClock = DayTemperatureClock(
        now: Date.init,
        timeZone: { [model] in model.timeZone },
        isOn: { [dayTemperaturePreference] in dayTemperaturePreference.isOn },
        pause: { try await Task.sleep(for: $0) }
    )
    private lazy var dayTemperatureScheduler = DayTemperatureScheduler(clock: dayTemperatureClock)
    let ribbonStrips = MenuBarRibbonStripCache()
    let countRoll = CountRollCoordinator(
        pause: { try await Task.sleep(for: $0) },
        isMotionReduced: { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    )
    private(set) lazy var ribbon = makeRibbon()
    private(set) lazy var notch = makeNotch()
    private(set) lazy var reminderAnnouncer = makeReminderAnnouncer()
    private lazy var reminderScheduler = makeReminderScheduler()
    lazy var ribbonScheduler = RibbonScheduler(coordinator: ribbon, model: model)
    private lazy var morningGlancePresenter: MorningGlancePresenter = {
        let presenter = MorningGlancePresenter(windowState: windowState)
        presenter.onPresented = { [usageSharing] in usageSharing.record(.morningGlance, at: Date()) }
        return presenter
    }()
    private(set) lazy var morningGlance = MorningGlanceCoordinator.app(
        model: model,
        gate: gate,
        dayClose: dayClose,
        popover: panel,
        presenter: morningGlancePresenter
    )
    private lazy var morningGlanceTrigger = MorningGlanceTrigger(coordinator: morningGlance)

    override init() {
        let gate = ProactiveGate(respectsFocus: respectFocusPreference.isOn)
        AppDependencyManager.shared.add(dependency: gate)
        self.gate = gate
        super.init()
        AppDependencyManager.shared.add(dependency: self.model)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        preferenceKeeper.start()
        languageModel.applyAppearance()
        PerfProbe.shared?.start(model: model)
        decideLaunchSurfaceStart(notification)
        workspaceShortcuts.start()
        workspaceLockMonitor.start()
        notch.start()
        statusBarAppearance.start()
        reminderScheduler.start()
        observeWidgetRequests()
        observeDayChanges()
        startUsageSharing()
        observeWindows(LaunchActivation.of(isDefaultLaunch: notification.userInfo?[NSApplication.launchIsDefaultUserInfoKey] as? Bool))
        Task { applicationsMoveOffer?.offerIfNeeded() }
        launchReading = Task {
            await focusSwitch.start()
            startDayTemperature()
            dayTemperatureScheduler.start()
            guard launchSurfaceStart == .now else { return }
            startProactiveSurfaces()
        }
    }

    private func decideLaunchSurfaceStart(_ notification: Notification) {
        launchSurfaceStart = LaunchSurfaceStart.of(
            isDefaultLaunch: notification.userInfo?[NSApplication.launchIsDefaultUserInfoKey] as? Bool,
            isActivationProhibited: NSApp.activationPolicy() == .prohibited
        )
        guard launchSurfaceStart == .afterTheOwnerEngages else { return }
        isAwaitingEngagement = true
        panel.onShown = { [weak self] in self?.ownerEngaged() }
        engagementObservation = NotificationCenter.default.addObserver(forName: NSApplication.didUpdateNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard NSApp.activationPolicy() != .prohibited else { return }
                self?.ownerEngaged()
            }
        }
    }

    // NB ADR 0066: a launch for an intent starts no pushed surface until the owner engages the app.
    private func ownerEngaged() {
        guard isAwaitingEngagement else { return }
        isAwaitingEngagement = false
        panel.onShown = nil
        engagementObservation.map(NotificationCenter.default.removeObserver)
        engagementObservation = nil
        Task {
            await launchReading?.value
            startProactiveSurfaces()
        }
    }

    private func startProactiveSurfaces() {
        startRibbon()
        dayCloseScheduler.start()
        morningGlanceTrigger.start()
        menuBarItemNotice.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        workspaceShortcuts.stop()
        model.prepareWidgetsForTermination()
        model.flushCache()
        preferenceKeeper.saveNow()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        ownerEngaged()
        Task { await model.takeWidgetRequests() }
        Task { await model.refreshOwnerSettings() }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard let link = urls.compactMap({ IncomingLink(url: $0, scheme: AppConfiguration.linkScheme) }).last else { return }
        switch link {
        case let .signIn(signInLink): windowState.waitingSignInLink = signInLink
        case let .widget(widgetLink): windowState.open(widgetLink, from: .widget)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        windowState.isMainWindowRequested = true
        menuBarItemNotice.recheck()
        return true
    }

    // NB ADR 0031: the app keeps running in the menu bar when the main window closes; ⌘Q quits.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
