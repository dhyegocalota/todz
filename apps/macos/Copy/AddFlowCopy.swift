enum AddFlowCopy {
    static var destinationHeader: String { Localized.text("Add to") }
    static var destinationPlaceholder: String { Localized.text("Workspace or project") }
    static var noDestination: String { Localized.text("No workspace or project matches.") }
    static var previewHint: String { Localized.text("↩ to confirm · Esc to edit") }
    static var destinationHint: String { Localized.text("↩ to add · ↑↓ to choose · Esc to go back") }
    static var moveTo: String { Localized.text("Move to…") }

    static func addTasks(count: Int) -> String {
        Localized.text("Add \(count) tasks")
    }

    static func moreTasks(count: Int) -> String {
        Localized.text("and \(count) more")
    }
}
