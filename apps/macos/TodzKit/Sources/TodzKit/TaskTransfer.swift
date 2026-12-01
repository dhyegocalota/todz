private let transferPrefix = "todz-task:"
private let fieldSeparator: Character = ":"

public enum TaskTransfer {
    public static func text(of key: TaskKey) -> String {
        "\(transferPrefix)\(key.projectIdentifier)\(fieldSeparator)\(key.number)"
    }

    public static func key(of text: String) -> TaskKey? {
        guard text.hasPrefix(transferPrefix) else { return nil }
        let fields = text.dropFirst(transferPrefix.count)
        guard let separatorIndex = fields.lastIndex(of: fieldSeparator) else { return nil }
        let projectIdentifier = fields[..<separatorIndex]
        guard !projectIdentifier.isEmpty, let number = Int(fields[fields.index(after: separatorIndex)...]) else { return nil }
        return TaskKey(projectIdentifier: String(projectIdentifier), number: number)
    }
}
