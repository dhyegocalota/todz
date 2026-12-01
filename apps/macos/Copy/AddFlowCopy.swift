enum AddFlowCopy {
    static var destinationHeader: String { Localized.text("Add to") }
    static var addTask: String { Localized.text("Add task") }
    static var moveTo: String { Localized.text("Move to…") }

    static func addTasks(count: Int) -> String {
        Localized.text("Add \(count) tasks")
    }

    static func moreTasks(count: Int) -> String {
        Localized.text("and \(count) more")
    }
}
