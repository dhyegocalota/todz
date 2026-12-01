public enum AlertSlot: CaseIterable, Sendable {
    case first
    case second

    var other: AlertSlot {
        self == .first ? .second : .first
    }
}

public struct AlertChoices: Equatable, Sendable {
    public let reminders: [ReminderPreset]

    public init(reminders: [ReminderPreset]) {
        self.reminders = reminders
    }

    public func chosen(in slot: AlertSlot) -> ReminderPreset? {
        switch slot {
        case .first: reminders.first
        case .second: reminders.dropFirst().first
        }
    }

    public func options(in slot: AlertSlot, kind: ReminderKind) -> [ReminderPreset] {
        let taken = chosen(in: slot.other)
        return ReminderPreset.presets(of: kind).filter { $0 != taken }
    }

    public func setting(_ preset: ReminderPreset?, in slot: AlertSlot) -> [ReminderPreset] {
        let kept = [preset, chosen(in: slot.other)].compactMap(\.self)
        return ReminderPreset.allCases.filter(kept.contains)
    }
}
