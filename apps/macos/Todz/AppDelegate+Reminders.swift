import Foundation
import TodzKit

extension AppDelegate {
    func makeReminderScheduler() -> ReminderScheduler {
        let announcer = ReminderAnnouncer(
            gate: gate,
            now: Date.init,
            pause: { try await Task.sleep(for: $0) },
            plan: { [model] in model.reminderPlan },
            announce: { [ribbon, notch] announcement in
                ribbon.announce(announcement)
                notch.announce(announcement)
            }
        )
        return ReminderScheduler(center: ReminderCenter(model: model), announcer: announcer, model: model)
    }
}
