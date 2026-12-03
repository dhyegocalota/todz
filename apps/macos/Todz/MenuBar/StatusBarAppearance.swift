import AppKit
import Observation

@MainActor @Observable final class StatusBarAppearance {
    private(set) var appearance: NSAppearance?
    @ObservationIgnored private let findButton: () -> NSStatusBarButton?
    @ObservationIgnored private var observation: NSKeyValueObservation?

    init(findButton: @escaping () -> NSStatusBarButton?) {
        self.findButton = findButton
    }

    func refresh() {
        guard observation == nil, let button = findButton() else { return }
        appearance = button.effectiveAppearance
        observation = button.observe(\.effectiveAppearance) { [weak self] button, _ in
            MainActor.assumeIsolated { self?.appearance = button.effectiveAppearance }
        }
    }
}
