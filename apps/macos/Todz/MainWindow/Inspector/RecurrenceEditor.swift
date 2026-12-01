import SwiftUI
import TodzKit

struct RecurrenceEditor: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading) {
            Picker(RecurrenceCopy.repeatTitle, selection: choice) {
                ForEach(RecurrenceChoice.allCases, id: \.self) { choice in
                    Text(RecurrenceCopy.title(of: choice)).tag(choice)
                }
            }
            .pickerStyle(.radioGroup)
            details
        }
        .padding()
    }

    @ViewBuilder private var details: some View {
        switch task.task.recurrence {
        case let .weekly(days)?:
            WeekdayToggles(days: days) { apply(TaskRecurrence.weekly(days: days).togglingDay($0)) }
        case let .monthly(day)?:
            Stepper(RecurrenceCopy.dayOfMonth(day), value: monthDay, in: TaskRecurrence.monthDays)
        case let .everyNDays(interval)?:
            Stepper(RecurrenceCopy.summary(of: .everyNDays(interval: interval)), value: intervalBinding(interval), in: TaskRecurrence.intervals)
        case .daily?, .weekdays?, nil:
            EmptyView()
        }
    }

    private var choice: Binding<RecurrenceChoice> {
        Binding {
            RecurrenceChoice(task.task.recurrence)
        } set: { picked in
            guard picked != RecurrenceChoice(task.task.recurrence) else { return }
            apply(picked.recurrence(referenceDate: referenceDate))
        }
    }

    private var monthDay: Binding<Int> {
        Binding {
            guard case let .monthly(day)? = task.task.recurrence else { return referenceDate.day }
            return day
        } set: { apply(.monthly(day: $0)) }
    }

    private func intervalBinding(_ current: Int) -> Binding<Int> {
        Binding { current } set: { apply(.everyNDays(interval: $0)) }
    }

    private var referenceDate: CalendarDate {
        guard let dueDate = task.task.dueDate else { return model.today }
        return dueDate
    }

    private func apply(_ recurrence: TaskRecurrence?) {
        Task { await model.updateRecurrence(task: task.key, recurrence: recurrence) }
    }
}

private struct WeekdayToggles: View {
    let days: [RecurrenceWeekday]
    let toggle: (RecurrenceWeekday) -> Void

    var body: some View {
        HStack {
            ForEach(RecurrenceWeekday.allCases, id: \.self) { day in
                Toggle(RecurrenceCopy.shortName(of: day), isOn: binding(of: day))
                    .toggleStyle(.button)
                    .accessibilityLabel(RecurrenceCopy.name(of: day))
            }
        }
    }

    private func binding(of day: RecurrenceWeekday) -> Binding<Bool> {
        Binding { days.contains(day) } set: { _ in toggle(day) }
    }
}
