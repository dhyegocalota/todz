import SwiftUI
import TodzKit

struct TaskRepeatMenu: View {
    let key: TaskKey
    let model: AppModel

    var body: some View {
        Menu(RecurrenceCopy.repeatTitle) {
            ForEach(RecurrenceChoice.allCases, id: \.self) { choice in
                Button(RecurrenceCopy.summary(of: recurrence(of: choice))) { apply(choice) }
            }
        }
        .disabled(model.boardTask(key) == nil)
    }

    private var referenceDate: CalendarDate {
        guard let dueDate = model.boardTask(key)?.task.dueDate else { return model.today }
        return dueDate
    }

    private func recurrence(of choice: RecurrenceChoice) -> TaskRecurrence? {
        choice.recurrence(referenceDate: referenceDate)
    }

    private func apply(_ choice: RecurrenceChoice) {
        Task { await model.updateRecurrence(task: key, recurrence: recurrence(of: choice)) }
    }
}
