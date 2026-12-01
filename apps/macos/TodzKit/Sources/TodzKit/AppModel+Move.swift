private let moveKeyPrefix = "move:"

extension AppModel {
    public func moveTargets(of key: TaskKey) -> [DestinationOption] {
        destinationOptions.filter { $0.projectIdentifier != key.projectIdentifier }
    }

    // NB ADR 0139: a move adds to the destination under the MCP move's key, then deletes the source, so a retry converges.
    public func move(task key: TaskKey, toProject destinationIdentifier: String) async {
        guard key.projectIdentifier != destinationIdentifier else { return }
        let isDestinationVisible = moveTargets(of: key).contains { $0.projectIdentifier == destinationIdentifier }
        guard isDestinationVisible, !isInLockedWorkspace(projectIdentifier: key.projectIdentifier) else { return refuseAsLocked() }
        guard let shown = board.applying(outbox).task(projectIdentifier: key.projectIdentifier, number: key.number) else { return }
        let draft = TaskDraft(title: shown.title, notes: shown.notes, dueDate: shown.dueDate, idempotencyKey: "\(moveKeyPrefix)\(key.projectIdentifier):\(key.number)")
        let arrivals = await write(target: .taskMove(key), retry: { await self.move(task: key, toProject: destinationIdentifier) }) { session in
            try await movedCopy(of: shown, draft: draft, projectIdentifier: destinationIdentifier, session: session)
        }
        guard let arrived = arrivals?.first else { return }
        place(arrived, projectIdentifier: destinationIdentifier)
        await delete(task: key)
    }

    private func movedCopy(of shown: TaskRecord, draft: TaskDraft, projectIdentifier: String, session: String) async throws -> [TaskRecord] {
        let added = try await service.addTasks(session: session, projectIdentifier: projectIdentifier, drafts: [draft])
        guard shown.state == .done else { return added.map(\.task) }
        let completed = try await service.completeTasks(session: session, projectIdentifier: projectIdentifier, numbers: added.map(\.task.number))
        return completed.map(\.task)
    }
}
