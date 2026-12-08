import Foundation
import Testing
@testable import TodzKit

private let privateMode = 0o600
private let brokenPlist = "<plist"

private func temporaryFolder(named name: String) -> URL {
    FileManager.default.temporaryDirectory.appending(path: "todz-\(name)-\(UUID().uuidString)")
}

@Suite final class PreferenceArchiveTests {
    let folder = temporaryFolder(named: "preferences")
    let systemFolder = temporaryFolder(named: "system-preferences")

    deinit {
        try? FileManager.default.removeItem(at: folder)
        try? FileManager.default.removeItem(at: systemFolder)
    }

    private func archive(of domain: EmptyDomain) -> PreferenceArchive {
        PreferenceArchive(defaults: domain.defaults, domainName: domain.name, folder: folder, systemFolder: systemFolder)
    }

    private func archiveFiles() throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
    }

    private func writeSystemFile(of domain: EmptyDomain, values: [String: Any]) throws {
        try FileManager.default.createDirectory(at: systemFolder, withIntermediateDirectories: true)
        let data = try PropertyListSerialization.data(fromPropertyList: values, format: .xml, options: 0)
        try data.write(to: systemFolder.appending(path: "\(domain.name).plist"))
    }

    @Test func savedSettingsComeBackInDefaultsThatLostThem() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        domain.defaults.set(true, forKey: UsageSharingPreference.askedStorageKey)
        try archive(of: domain).save()
        domain.defaults.removePersistentDomain(forName: domain.name)
        #expect(!NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
        try archive(of: domain).restore()
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
        #expect(UsageSharingPreference(defaults: domain.defaults, domainName: domain.name).hasBeenAsked)
    }

    @Test func theArchiveWinsOverStaleDefaults() throws {
        let domain = try EmptyDomain()
        domain.defaults.set("0.4.2", forKey: UpdateNote.lastLaunchedVersionStorageKey)
        try archive(of: domain).save()
        domain.defaults.set("0.4.0", forKey: UpdateNote.lastLaunchedVersionStorageKey)
        domain.defaults.set("0.4.0", forKey: UpdateNote.pendingVersionStorageKey)
        try archive(of: domain).restore()
        #expect(domain.defaults.string(forKey: UpdateNote.lastLaunchedVersionStorageKey) == "0.4.2")
        #expect(domain.defaults.string(forKey: UpdateNote.pendingVersionStorageKey) == nil)
    }

    @Test func withoutAnArchiveTheSettingsOnDiskAreRecovered() throws {
        let domain = try EmptyDomain()
        try writeSystemFile(of: domain, values: [NotchPreference.isOnStorageKey: true, UsageSharingPreference.askedStorageKey: true])
        try archive(of: domain).restore()
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
        #expect(UsageSharingPreference(defaults: domain.defaults, domainName: domain.name).hasBeenAsked)
    }

    @Test func theArchiveWinsOverTheSettingsOnDisk() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(false, forKey: NotchPreference.isOnStorageKey)
        try archive(of: domain).save()
        try writeSystemFile(of: domain, values: [NotchPreference.isOnStorageKey: true])
        try archive(of: domain).restore()
        #expect(!NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }

    @Test func nothingSavedLeavesTheDefaultsAlone() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        try archive(of: domain).restore()
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }

    @Test func anEmptyDomainNeverOverwritesTheArchive() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        try archive(of: domain).save()
        let emptied = try EmptyDomain()
        try PreferenceArchive(defaults: emptied.defaults, domainName: domain.name, folder: folder, systemFolder: systemFolder).save()
        domain.defaults.removePersistentDomain(forName: domain.name)
        try archive(of: domain).restore()
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }

    @Test func theArchiveIsPrivateAndLeavesNoDraftBehind() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        try archive(of: domain).save()
        domain.defaults.set(false, forKey: NotchPreference.isOnStorageKey)
        try archive(of: domain).save()
        let files = try archiveFiles()
        let file = try #require(files.first)
        #expect(files.count == 1)
        let attributes = try FileManager.default.attributesOfItem(atPath: file.path())
        #expect(attributes[.posixPermissions] as? Int == privateMode)
    }

    @Test func aBrokenArchiveIsRefusedAndChangesNothing() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data(brokenPlist.utf8).write(to: folder.appending(path: "\(domain.name).plist"))
        #expect(throws: PreferenceArchiveError.unreadable) { try self.archive(of: domain).restore() }
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }
}
