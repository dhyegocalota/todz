import AppKit
import Observation

@MainActor @Observable final class StatusBarAppearance {
    private(set) var appearance: NSAppearance?
    @ObservationIgnored private let findButton: () -> NSStatusBarButton?
    @ObservationIgnored private var observation: NSKeyValueObservation?
    @ObservationIgnored private var windowObservation: (any NSObjectProtocol)?

    init(findButton: @escaping () -> NSStatusBarButton?) {
        self.findButton = findButton
    }

    func start() {
        refresh()
        guard observation == nil else { return }
        windowObservation = NotificationCenter.default.addObserver(forName: NSWindow.didChangeScreenNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    func refresh() {
        guard observation == nil, let button = findButton() else { return }
        appearance = button.effectiveAppearance
        observation = button.observe(\.effectiveAppearance) { [weak self] button, _ in
            MainActor.assumeIsolated { self?.appearance = button.effectiveAppearance }
        }
        stopWatchingWindows()
    }

    private func stopWatchingWindows() {
        guard let windowObservation else { return }
        NotificationCenter.default.removeObserver(windowObservation)
        self.windowObservation = nil
    }
}
