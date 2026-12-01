extension AppModel {
    public func moveTargets(of key: TaskKey) -> [DestinationOption] {
        []
    }

    public func move(task key: TaskKey, toProject destinationIdentifier: String) async {}
}
