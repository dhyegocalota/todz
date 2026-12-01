extension AppModel {
    public func duplicate(task key: TaskKey) async {
        guard let shown = board.applying(outbox).task(projectIdentifier: key.projectIdentifier, number: key.number) else { return }
        let draft = TaskDraft(title: shown.title, notes: shown.notes, dueDate: shown.dueDate, idempotencyKey: makeIdempotencyKey())
        selectionsAtAdd.updateValue(selectedTask, forKey: draft.idempotencyKey)
        enqueue(.add(projectIdentifier: key.projectIdentifier, draft: draft))
    }
}
