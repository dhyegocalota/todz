public struct TaskKey: Codable, Hashable, Sendable, Identifiable {
    public let projectIdentifier: String
    public let number: Int

    public var id: Self {
        self
    }

    public init(projectIdentifier: String, number: Int) {
        self.projectIdentifier = projectIdentifier
        self.number = number
    }
}
