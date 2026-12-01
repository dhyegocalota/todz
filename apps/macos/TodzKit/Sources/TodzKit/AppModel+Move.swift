extension AppModel {
    public func moveTargets(of key: TaskKey) -> [DestinationOption] {
        destinationOptions.filter { $0.projectIdentifier != key.projectIdentifier }
    }

    public func move(task key: TaskKey, toProject destinationIdentifier: String) async {}
}
