extension AppModel {
    public func addTask(title: String, projectIdentifier: String, dueDate: CalendarDate?, selection: AddedTaskSelection = .selectWhenSaved) async {
        await addTasks(titles: [title], projectIdentifier: projectIdentifier, dueDate: dueDate, selection: selection)
    }

    // NB ADR 0138: a list is checked whole before any line is queued, and each line is its own outbox change, in order.
    public func addTasks(titles: [String], projectIdentifier: String, dueDate: CalendarDate?, selection: AddedTaskSelection = .keepSelection) async {
        let issue = RuleCheck.issue(ofBatch: titles)
        ruleIssues[.newTask(projectIdentifier: projectIdentifier)] = issue
        guard issue == nil else { return }
        let selectsWhenSaved = selection == .selectWhenSaved && titles.count == 1
        titles.forEach { title in
            let draft = TaskDraft(title: title, notes: nil, dueDate: dueDate, idempotencyKey: makeIdempotencyKey())
            if selectsWhenSaved { selectionsAtAdd.updateValue(selectedTask, forKey: draft.idempotencyKey) }
            enqueue(.add(projectIdentifier: projectIdentifier, draft: draft))
        }
    }

    public func complete(task key: TaskKey) async {
        enqueue(.state(key, .done, at: now()))
    }

    public func reopen(task key: TaskKey) async {
        enqueue(.state(key, .open, at: now()))
    }

    public func updateTitle(task key: TaskKey, title: String) async {
        let issue = TextCheck.issue(ofTitle: title)
        ruleIssues[.taskField(key, .title)] = issue
        guard issue == nil else { return }
        enqueue(.field(key, .title(title)))
    }

    public func updateNotes(task key: TaskKey, notes: String?) async {
        let issue = notes.flatMap(TextCheck.issue(ofNotes:))
        ruleIssues[.taskField(key, .notes)] = issue
        guard issue == nil else { return }
        enqueue(.field(key, .notes(notes)))
    }

    public func commitNotes(task key: TaskKey, draft: String) async {
        let issue = TextCheck.issue(ofNotes: draft)
        ruleIssues[.taskField(key, .notes)] = issue
        guard issue == nil else {
            unsavedNotes[key] = draft
            return
        }
        unsavedNotes[key] = nil
        let isBlank = draft.allSatisfy(\.isWhitespace)
        let notes: String? = isBlank ? nil : draft
        let shownNotes = board.applying(outbox).task(projectIdentifier: key.projectIdentifier, number: key.number)?.notes
        guard notes != shownNotes else { return }
        await updateNotes(task: key, notes: notes)
    }

    public func discardUnsavedNotes(task key: TaskKey) {
        unsavedNotes[key] = nil
        ruleIssues[.taskField(key, .notes)] = nil
    }

    public func updateDueDate(task key: TaskKey, dueDate: CalendarDate?) async {
        let shown = board.applying(outbox).task(projectIdentifier: key.projectIdentifier, number: key.number)
        enqueue(.field(key, .dueDate(dueDate)))
        let isDateCleared = dueDate == nil
        guard isDateCleared, let shown else { return }
        if shown.dueTime != nil {
            enqueue(.field(key, .dueTime(nil)))
        }
        guard !shown.reminders.isEmpty else { return }
        enqueue(.field(key, .reminders([])))
    }

    public func updateDueTime(task key: TaskKey, dueTime: WallTime?) async {
        enqueue(.field(key, .dueTime(dueTime)))
    }

    public func updateDue(task key: TaskKey, dueDate: CalendarDate, dueTime: WallTime?) async {
        let shown = board.applying(outbox).task(projectIdentifier: key.projectIdentifier, number: key.number)
        let isNewDate = dueDate != shown?.dueDate
        let isNewTime = dueTime != shown?.dueTime
        if isNewDate {
            await updateDueDate(task: key, dueDate: dueDate)
        }
        guard isNewTime else { return }
        await updateDueTime(task: key, dueTime: dueTime)
    }

    // NB ADR 0144: notification permission is asked when the owner sets a reminder in the app, never before.
    public func updateReminders(task key: TaskKey, reminders: [ReminderPreset]) async {
        enqueue(.field(key, .reminders(reminders)))
        guard !reminders.isEmpty else { return }
        remindersSetCount += 1
    }

    public func updateRecurrence(task key: TaskKey, recurrence: TaskRecurrence?) async {
        let issue = recurrence.flatMap { $0.isValid ? nil : RuleIssue.recurrenceInvalid }
        ruleIssues[.taskField(key, .recurrence)] = issue
        guard issue == nil else { return }
        enqueue(.field(key, .recurrence(recurrence)))
    }

    public func move(task key: TaskKey, placement: TaskPlacement) async {
        enqueue(.field(key, .placement(placement)))
    }

    public func delete(task key: TaskKey) async {
        guard !isInLockedWorkspace(projectIdentifier: key.projectIdentifier) else { refuseAsLocked(); return }
        guard let shown = board.task(projectIdentifier: key.projectIdentifier, number: key.number) else { return }
        let isDeleted = await write(target: .taskRemoval(key), retry: { await self.delete(task: key) }) { session in
            try await taskDeletionIsDone {
                try await service.deleteTask(session: session, projectIdentifier: key.projectIdentifier, number: key.number, title: shown.title)
            }
        }
        guard isDeleted != nil else { return keepChangedTask(key) }
        forget(task: key)
    }

    func forget(task key: TaskKey) {
        board.remove(projectIdentifier: key.projectIdentifier, numbers: [key.number])
        outbox = outbox.droppingChanges(taskKey: key, isHeadSent: headInFlightSession == session)
        keepOutbox()
        keepProject(identifier: key.projectIdentifier)
        guard selectedTask == key else { return }
        selectedTask = nil
    }

    private func keepChangedTask(_ key: TaskKey) {
        let target = WriteTarget.taskRemoval(key)
        guard ruleIssues[target] == .confirmationMismatch else { return }
        ruleIssues[target] = nil
        raise(.taskChangedBeforeDelete)
        requestPull(projectIdentifier: key.projectIdentifier)
    }

    private func taskDeletionIsDone(_ deletion: () async throws -> Void) async throws -> Bool {
        do {
            try await deletion()
        } catch OwnerAPIError.taskNotFound {}
        return true
    }

    public func loadHistory(task key: TaskKey) async {
        guard session != nil else { return }
        histories[key] = .loading
        do {
            let entries = try await request {
                try await service.readHistory(session: $0, projectIdentifier: key.projectIdentifier, number: key.number)
            }
            histories[key] = .loaded(entries)
        } catch {
            guard session != nil else { return }
            histories[key] = .failed(HistoryFailure.of(isOffline: isOffline))
        }
    }
}
