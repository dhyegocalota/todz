private let oneFieldDescription = "A task patch holds exactly one field."

public enum TaskPatch: Codable, Sendable, Equatable {
    case title(String)
    case notes(String?)
    case dueDate(CalendarDate?)
    case dueTime(WallTime?)
    case reminders([ReminderPreset])
    case placement(TaskPlacement)
    case recurrence(TaskRecurrence?)

    enum CodingKeys: String, CodingKey {
        case title
        case notes
        case dueDate
        case dueTime
        case reminders
        case placement
        case recurrence
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        guard let key = container.allKeys.first, container.allKeys.count == 1 else {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: decoder.codingPath, debugDescription: oneFieldDescription))
        }
        switch key {
        case .title:
            self = .title(try container.decode(String.self, forKey: .title))
        case .notes:
            self = .notes(try container.decodeIfPresent(String.self, forKey: .notes))
        case .dueDate:
            self = .dueDate(try container.decodeIfPresent(CalendarDate.self, forKey: .dueDate))
        case .dueTime:
            self = .dueTime(try container.decodeIfPresent(WallTime.self, forKey: .dueTime))
        case .reminders:
            self = .reminders(try container.decode([ReminderPreset].self, forKey: .reminders))
        case .placement:
            self = .placement(try container.decode(TaskPlacement.self, forKey: .placement))
        case .recurrence:
            self = .recurrence(try container.decodeIfPresent(TaskRecurrence.self, forKey: .recurrence))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case let .title(title):
            try container.encode(title, forKey: .title)
        case let .notes(notes):
            try container.encode(notes, forKey: .notes)
        case let .dueDate(dueDate):
            try container.encode(dueDate, forKey: .dueDate)
        case let .dueTime(dueTime):
            try container.encode(dueTime, forKey: .dueTime)
        case let .reminders(reminders):
            try container.encode(reminders, forKey: .reminders)
        case let .placement(placement):
            try container.encode(placement, forKey: .placement)
        case let .recurrence(recurrence):
            try container.encode(recurrence, forKey: .recurrence)
        }
    }

    var writeField: TaskWriteField {
        switch self {
        case .title: .title
        case .notes: .notes
        case .dueDate: .dueDate
        case .dueTime: .dueTime
        case .reminders: .reminders
        case .placement: .order
        case .recurrence: .recurrence
        }
    }
}
