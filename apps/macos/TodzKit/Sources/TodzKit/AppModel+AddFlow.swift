extension AppModel {
    public var destinationOptions: [DestinationOption] {
        []
    }

    public var choosesAddDestination: Bool {
        false
    }

    public func addDestination(for surface: AddSurface, fallback: AddTaskDestination) -> AddTaskDestination {
        fallback
    }

    public func rememberAddDestination(_ destination: AddTaskDestination, for surface: AddSurface) {}

    public func addTasks(titles: [String], projectIdentifier: String, dueDate: CalendarDate?, selection: AddedTaskSelection = .keepSelection) async {}
}
