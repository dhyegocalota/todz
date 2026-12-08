import SwiftUI
import TodzKit

struct DuePicker: View {
    let task: BoardTask
    let model: AppModel
    let done: () -> Void
    @State private var pickedDay: Date
    @State private var pickedTime: Date
    @State private var isTimed: Bool

    init(task: BoardTask, model: AppModel, done: @escaping () -> Void) {
        self.task = task
        self.model = model
        self.done = done
        _pickedDay = State(initialValue: Self.shownDay(of: task, today: model.today).start(in: model.timeZone))
        _pickedTime = State(initialValue: Self.shownTime(of: task).date(on: model.today, in: model.timeZone))
        _isTimed = State(initialValue: task.task.dueTime != nil)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.small) {
            Text(ReminderChipCopy.dueDate)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(DueDateChoice.allCases, id: \.self) { choice in
                DuePresetRow(title: ReminderChipCopy.name(of: choice), detail: detail(of: choice), isCurrent: isCurrent(choice), isMarked: choice == markedChoice) { apply(choice) }
            }
            Divider()
            Text(ReminderChipCopy.custom)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: ComfortMetrics.Spacing.large) {
                DatePicker(ReminderChipCopy.dueDate, selection: $pickedDay, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                timeColumn
            }
            .frame(maxWidth: .infinity)
            Divider()
            HStack {
                if task.task.dueDate != nil {
                    FormButton(title: MenuBarCopy.noDate, busyTitle: nil, kind: .quiet, isBusy: false, disabledReason: nil, action: clear)
                }
                Spacer()
                FormButton(title: SheetCopy.cancel, busyTitle: nil, kind: .cancel, isBusy: false, disabledReason: nil, action: done)
                    .keyboardShortcut(.cancelAction)
                FormButton(title: ReminderChipCopy.save, busyTitle: nil, kind: .primary, isBusy: false, disabledReason: nil, action: save)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: FormMetrics.sheetMinimumWidth)
    }

    @ViewBuilder private var timeColumn: some View {
        VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.small) {
            if isTimed {
                DatePicker(ReminderChipCopy.dueTime, selection: $pickedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.stepperField)
                    .labelsHidden()
                Button(ReminderChipCopy.removeTime) { isTimed = false }
            }
            if !isTimed {
                Button(ReminderChipCopy.addTime) { isTimed = true }
            }
        }
        .todzMotion(.expand, value: isTimed)
    }

    private static func shownDay(of task: BoardTask, today: CalendarDate) -> CalendarDate {
        guard let dueDate = task.task.dueDate else { return today }
        return dueDate
    }

    private static func shownTime(of task: BoardTask) -> WallTime {
        guard let dueTime = task.task.dueTime else { return DueTimeChoices.defaultTime }
        return dueTime
    }

    private func detail(of choice: DueDateChoice) -> String {
        DayFormat.shortWeekdayAndDay(day: choice.dueDate(today: model.today), timeZone: model.timeZone)
    }

    private var markedChoice: DueDateChoice? {
        DueDateChoice.marked(dueDate: task.task.dueDate, dueTime: task.task.dueTime, today: model.today)
    }

    private func isCurrent(_ choice: DueDateChoice) -> Bool {
        choice.isCurrent(dueDate: task.task.dueDate, dueTime: task.task.dueTime, today: model.today)
    }

    private func apply(_ choice: DueDateChoice) {
        let dueDate = choice.dueDate(today: model.today)
        let dueTime = choice.dueTime(keeping: task.task.dueTime)
        Task { await model.updateDue(task: task.key, dueDate: dueDate, dueTime: dueTime) }
        done()
    }

    private func save() {
        let dueDate = CalendarDate.today(in: model.timeZone, at: pickedDay)
        let dueTime = isTimed ? WallTime.now(in: model.timeZone, at: pickedTime) : nil
        Task { await model.updateDue(task: task.key, dueDate: dueDate, dueTime: dueTime) }
        done()
    }

    private func clear() {
        Task { await model.updateDueDate(task: task.key, dueDate: nil) }
        done()
    }
}
