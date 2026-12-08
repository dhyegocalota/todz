import Foundation
import os
import TodzKit

private let saveDelay: Duration = .milliseconds(500)
private let logCategory = "preferences"

@MainActor final class PreferenceKeeper {
    private let archives: [PreferenceArchive]
    private let logger = Logger(subsystem: "dev.todz", category: logCategory)
    private var observation: (any NSObjectProtocol)?
    private var pendingSave: Task<Void, Never>?

    init(archives: [PreferenceArchive]) {
        self.archives = archives
        archives.forEach(restore)
    }

    func start() {
        observation = NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.scheduleSave() }
        }
        saveNow()
    }

    func saveNow() {
        pendingSave?.cancel()
        pendingSave = nil
        archives.forEach(save)
    }

    private func scheduleSave() {
        pendingSave?.cancel()
        pendingSave = Task { [weak self] in
            do {
                try await Task.sleep(for: saveDelay)
            } catch {
                return
            }
            self?.saveNow()
        }
    }

    private func restore(_ archive: PreferenceArchive) {
        do {
            try archive.restore()
        } catch {
            logger.error("The saved settings could not be restored: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func save(_ archive: PreferenceArchive) {
        do {
            try archive.save()
        } catch {
            logger.error("The settings could not be saved: \(error.localizedDescription, privacy: .public)")
        }
    }
}
