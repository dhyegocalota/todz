import Foundation
import TodzKit

extension AppDelegate {
    func makeReminderAnnouncer() -> ReminderAnnouncer {
        let overdueFlag = OverdueFlagPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain)
        return ReminderAnnouncer(
            gate: gate,
            now: Date.init,
            pause: { try await Task.sleep(for: $0) },
            plan: { [model] in model.reminderPlan },
            overdue: { [model] in overdueFlag.isOn ? model.overdueBoard : nil },
            ledger: overdueFlag,
            announce: { [ribbon, notch] announcement in
                ribbon.announce(announcement)
                notch.announce(.reminder(announcement))
            },
            announceOverdue: { [ribbon, notch] moment in
                ribbon.announceOverdue(moment)
                notch.announce(.overdue(moment))
            }
        )
    }

    func makeReminderScheduler() -> ReminderScheduler {
        ReminderScheduler(center: ReminderCenter(model: model), announcer: reminderAnnouncer, model: model)
    }
}
