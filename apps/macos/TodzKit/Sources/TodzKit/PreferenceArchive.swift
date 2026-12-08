import Foundation

private let archiveFileExtension = "plist"

public enum PreferenceArchiveError: Error, Equatable {
    case unreadable
    case unwritable
}

// NB ADR 0149: the settings live in a private file beside the session as well as in the defaults, and the file wins at launch.
public struct PreferenceArchive {
    private let defaults: UserDefaults
    private let domainName: String
    private let folder: URL
    private let systemFile: URL

    public init(defaults: UserDefaults, domainName: String, folder: URL, systemFolder: URL) {
        self.defaults = defaults
        self.domainName = domainName
        self.folder = folder
        systemFile = systemFolder.appending(path: domainName).appendingPathExtension(archiveFileExtension)
    }

    private var archiveFile: URL {
        folder.appending(path: domainName).appendingPathExtension(archiveFileExtension)
    }

    public func restore() throws {
        let sourceFile = [archiveFile, systemFile].first { FileManager.default.fileExists(atPath: $0.path(percentEncoded: false)) }
        guard let sourceFile else { return }
        defaults.setPersistentDomain(try Self.values(in: sourceFile), forName: domainName)
    }

    public func save() throws {
        guard let values = defaults.persistentDomain(forName: domainName) else { return }
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0)
            try PrivateFile.write(data, to: archiveFile)
        } catch {
            throw PreferenceArchiveError.unwritable
        }
    }

    private static func values(in file: URL) throws -> [String: Any] {
        do {
            let data = try Data(contentsOf: file)
            guard let values = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
                throw PreferenceArchiveError.unreadable
            }
            return values
        } catch {
            throw PreferenceArchiveError.unreadable
        }
    }
}
