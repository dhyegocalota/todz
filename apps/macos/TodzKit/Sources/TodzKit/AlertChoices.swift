public enum AlertSlot: CaseIterable, Sendable {
    case first
    case second
}

public struct AlertChoices: Equatable, Sendable {
    public let reminders: [ReminderPreset]

    public init(reminders: [ReminderPreset]) {
        self.reminders = reminders
    }

    public func chosen(in slot: AlertSlot) -> ReminderPreset? {
        nil
    }

    public func options(in slot: AlertSlot, kind: ReminderKind) -> [ReminderPreset] {
        []
    }

    public func setting(_ preset: ReminderPreset?, in slot: AlertSlot) -> [ReminderPreset] {
        []
    }
}
