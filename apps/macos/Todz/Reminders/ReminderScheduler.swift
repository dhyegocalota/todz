import AppKit
import Observation
import TodzKit

private let refreshingNotifications: [Notification.Name] = [
    .NSSystemTimeZoneDidChange,
    .NSSystemClockDidChange,
    .NSCalendarDayChanged,
    UserDefaults.didChangeNotification,
]

// NB ADR 0144: every board, lock, language and time-zone change reconciles the pending reminders and rearms the announcer.
@MainActor final class ReminderScheduler {
    private let center: ReminderCenter
    private let announcer: ReminderAnnouncer
    private let model: AppModel
    private var observations: [any NSObjectProtocol] = []
    private var planReaction: Task<Void, Never>?
    private var accessReaction: Task<Void, Never>?

    init(center: ReminderCenter, announcer: ReminderAnnouncer, model: AppModel) {
        self.center = center
        self.announcer = announcer
        self.model = model
    }

    func start() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        observations =
            refreshingNotifications.map { observe($0, in: .default) }
            + [observe(NSWorkspace.didWakeNotification, in: workspaceCenter)]
        center.start()
        observePlan()
        observeRemindersSet()
        announcer.refresh()
    }

    private func refresh() {
        center.reconcile()
        announcer.refresh()
    }

    private func observe(_ name: Notification.Name, in notificationCenter: NotificationCenter) -> any NSObjectProtocol {
        notificationCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    private func observePlan() {
        withObservationTracking {
            _ = model.reminderPlan
            _ = model.overdueBoard
        } onChange: { [weak self] in
            MainActor.assumeIsolated {
                self?.planReaction = Task { [weak self] in
                    self?.refresh()
                    self?.observePlan()
                }
            }
        }
    }

    private func observeRemindersSet() {
        withObservationTracking {
            _ = model.remindersSetCount
        } onChange: { [weak self] in
            MainActor.assumeIsolated {
                self?.accessReaction = Task { [weak self] in
                    await self?.center.askAccess()
                    self?.observeRemindersSet()
                }
            }
        }
    }
}
