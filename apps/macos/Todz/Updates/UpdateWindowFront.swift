import AppKit
import TodzKit

@MainActor final class UpdateWindowFront {
    private var observation: (any NSObjectProtocol)?

    func begin() {
        NSApp.activate()
        raiseUpdateWindows()
        guard observation == nil else { return }
        observation = NotificationCenter.default.addObserver(forName: NSApplication.didUpdateNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.raiseUpdateWindows() }
        }
    }

    func end() {
        observation.map(NotificationCenter.default.removeObserver)
        observation = nil
    }

    private func raiseUpdateWindows() {
        let loweredWindows = NSApp.windows.filter { window in
            let isUpdateWindow = UpdateWindow.isUpdateWindow(controllerClassName: window.windowController.map { NSStringFromClass(type(of: $0)) })
            return isUpdateWindow && window.isVisible && window.level != .floating
        }
        guard !loweredWindows.isEmpty else { return }
        loweredWindows.forEach { window in
            window.level = .floating
            window.orderFrontRegardless()
        }
        NSApp.activate()
    }
}
