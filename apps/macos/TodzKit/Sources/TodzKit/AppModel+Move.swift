extension AppModel {
    public func moveTargets(of key: TaskKey) -> [DestinationOption] {
        destinationOptions.filter { $0.projectIdentifier != key.projectIdentifier }
    }

    // NB ADR 0139: the app moves through the owner move route of ADR 0133, only between projects of visible workspaces.
    public func move(task key: TaskKey, toProject destinationIdentifier: String) async {
        guard key.projectIdentifier != destinationIdentifier else { return }
        let isDestinationVisible = moveTargets(of: key).contains { $0.projectIdentifier == destinationIdentifier }
        guard isDestinationVisible, !isInLockedWorkspace(projectIdentifier: key.projectIdentifier) else { return refuseAsLocked() }
        guard board.task(projectIdentifier: key.projectIdentifier, number: key.number) != nil else { return }
        let waiting = outbox.changes(taskKey: key, isHeadSent: headInFlightSession == session)
        let arrived = await write(target: .taskMove(key), retry: { await self.move(task: key, toProject: destinationIdentifier) }) { session in
            try await service.moveTask(session: session, projectIdentifier: key.projectIdentifier, number: key.number, destinationIdentifier: destinationIdentifier)
        }
        guard let arrived else { return }
        place(arrived, projectIdentifier: destinationIdentifier)
        forget(task: key)
        let arrivalKey = TaskKey(projectIdentifier: destinationIdentifier, number: arrived.number)
        waiting.forEach { enqueue($0.rekeyed(to: arrivalKey)) }
    }
}
