import Foundation

private let labelSeparator = " › "

public struct DestinationOption: Hashable, Sendable, Identifiable {
    public let projectIdentifier: String
    public let workspaceName: String
    public let projectName: String

    public var id: String {
        projectIdentifier
    }

    public var label: String {
        workspaceName + labelSeparator + projectName
    }

    func matches(query: String) -> Bool {
        query.split(whereSeparator: \.isWhitespace).allSatisfy { label.localizedStandardContains($0) }
    }
}
