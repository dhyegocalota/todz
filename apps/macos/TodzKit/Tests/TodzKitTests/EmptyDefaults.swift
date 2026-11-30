import Foundation
import Testing

private let testDomainPrefix = "dev.todz.tests."
private let staleTestDomainAge: TimeInterval = 10 * 60

final class TestDomains: @unchecked Sendable {
    static let shared = TestDomains()
    private let lock = NSLock()
    private var names: [String] = []

    private init() {
        removeStaleTestDomains()
        atexit { TestDomains.shared.removeAll() }
    }

    func newName() -> String {
        let name = testDomainPrefix + UUID().uuidString
        lock.withLock { names.append(name) }
        return name
    }

    func removeAll() {
        lock.withLock { names }.forEach(removeTestDomain(named:))
    }
}

private let preferencesFolder = FileManager.default.homeDirectoryForCurrentUser.appending(path: "Library/Preferences")

func testDomainFile(named name: String) -> URL {
    preferencesFolder.appending(path: "\(name).plist")
}

private func removeStaleTestDomains() {
    let cutoff = Date().addingTimeInterval(-staleTestDomainAge)
    guard let files = try? FileManager.default.contentsOfDirectory(at: preferencesFolder, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
    files
        .filter { $0.lastPathComponent.hasPrefix(testDomainPrefix) }
        .filter { file in
            guard let modified = try? file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate else { return false }
            return modified < cutoff
        }
        .forEach { try? FileManager.default.removeItem(at: $0) }
}

func removeTestDomain(named name: String) {
    guard let defaults = UserDefaults(suiteName: name) else { return }
    defaults.removePersistentDomain(forName: name)
    defaults.synchronize()
    let file = testDomainFile(named: name)
    guard FileManager.default.fileExists(atPath: file.path) else { return }
    do {
        try FileManager.default.removeItem(at: file)
    } catch {
        Issue.record("the test defaults domain \(name) stays on disk: \(error)")
    }
}

struct EmptyDomain {
    let name = TestDomains.shared.newName()
    let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: name))
    }
}

func emptyDefaults() throws -> UserDefaults {
    try EmptyDomain().defaults
}
