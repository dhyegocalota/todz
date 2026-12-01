import AppKit
import SwiftUI
import TodzKit

private let notificationSettingsAddress = "x-apple.systempreferences:com.apple.Notifications-Settings.extension"

struct ReminderMenuContent: View {
    let task: BoardTask
    @Environment(AppModel.self) private var model

    var body: some View {
        ForEach(AlertSlot.allCases, id: \.self) { slot in
            Section(title(of: slot)) {
                Picker(title(of: slot), selection: choice(in: slot)) {
                    Text(ReminderChipCopy.none).tag(ReminderPreset?.none)
                    ForEach(choices.options(in: slot, kind: kind), id: \.self) { preset in
                        Text(ReminderCopy.name(of: preset)).tag(ReminderPreset?.some(preset))
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
        }
        if model.notificationAccess == .denied {
            Divider()
            Text(ReminderChipCopy.notificationsOff)
            Button(ReminderChipCopy.openSystemSettings, action: openSystemSettings)
        }
    }

    private var choices: AlertChoices {
        AlertChoices(reminders: task.task.reminders)
    }

    private var kind: ReminderKind {
        task.task.dueTime == nil ? .allDay : .timed
    }

    private func title(of slot: AlertSlot) -> String {
        slot == .first ? ReminderChipCopy.reminder : ReminderChipCopy.secondReminder
    }

    private func choice(in slot: AlertSlot) -> Binding<ReminderPreset?> {
        Binding {
            choices.chosen(in: slot)
        } set: { preset in
            let reminders = choices.setting(preset, in: slot)
            guard reminders != task.task.reminders else { return }
            Task { await model.updateReminders(task: task.key, reminders: reminders) }
        }
    }

    private func openSystemSettings() {
        guard let address = URL(string: notificationSettingsAddress) else { return }
        NSWorkspace.shared.open(address)
    }
}
