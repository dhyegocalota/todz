import Foundation
import TodzKit
import UserNotifications

private let categoryIdentifier = "reminder"
private let doneActionIdentifier = "done"
private let snoozeActionIdentifier = "snooze"
private let identifierKey = "identifier"

// NB ADR 0144: a snooze posts the same notification once more 10 minutes later.
private let snoozeInterval: TimeInterval = 10 * 60

private struct ReminderResponse: Sendable {
    let action: String
    let identifier: String
    let title: String
    let body: String
}

@MainActor final class ReminderCenter: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private let model: AppModel
    private var reconciling: Task<Void, Never>?

    init(model: AppModel) {
        self.model = model
    }

    func start() {
        center.delegate = self
        center.setNotificationCategories([category])
        Task { await readAccess() }
    }

    // NB ADR 0144: notification permission is asked when the owner sets a reminder in the app, never before.
    func askAccess() async {
        let settings = await center.notificationSettings()
        let isUnasked = settings.authorizationStatus == .notDetermined
        if isUnasked { _ = try? await center.requestAuthorization(options: [.alert, .sound]) }
        await readAccess()
    }

    func reconcile() {
        reconciling?.cancel()
        reconciling = Task { await reconcileNow() }
    }

    private func readAccess() async {
        let settings = await center.notificationSettings()
        model.notificationAccess = NotificationAccess(settings.authorizationStatus)
        reconcile()
    }

    private func reconcileNow() async {
        let plan = model.reminderPlan
        let isAllowed = model.notificationAccess == .allowed
        let wanted = isAllowed ? plan.pending(now: Date()) : []
        let pending = await center.pendingNotificationRequests().map(Self.pendingReminder)
        guard !Task.isCancelled else { return }
        let timeZone = model.timeZone
        let change = ReminderReconcile(wanted: wanted, pending: pending, openTasks: plan.openTasks) { Self.body(of: $0, timeZone: timeZone) }
        center.removePendingNotificationRequests(withIdentifiers: change.removals)
        for reminder in change.additions {
            try? await center.add(request(for: reminder, timeZone: timeZone))
        }
    }

    private func request(for reminder: PlannedReminder, timeZone: TimeZone) -> UNNotificationRequest {
        let content = content(title: reminder.title, body: Self.body(of: reminder, timeZone: timeZone), identifier: reminder.identifier)
        let trigger = UNCalendarNotificationTrigger(dateMatching: reminder.components, repeats: false)
        return UNNotificationRequest(identifier: reminder.identifier, content: content, trigger: trigger)
    }

    private func content(title: String, body: String, identifier: String) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = categoryIdentifier
        content.userInfo = [identifierKey: identifier]
        return content
    }

    private var category: UNNotificationCategory {
        let done = UNNotificationAction(identifier: doneActionIdentifier, title: ReminderCopy.done)
        let snooze = UNNotificationAction(identifier: snoozeActionIdentifier, title: ReminderCopy.snooze)
        return UNNotificationCategory(
            identifier: categoryIdentifier,
            actions: [done, snooze],
            intentIdentifiers: [],
            hiddenPreviewsBodyPlaceholder: ReminderChipCopy.reminder,
            options: []
        )
    }

    private static func body(of reminder: PlannedReminder, timeZone: TimeZone) -> String {
        let fireDay = CalendarDate.today(in: timeZone, at: reminder.fireAt)
        let fireTime = WallTime.now(in: timeZone, at: reminder.fireAt)
        let due = DuePhrase(dueDate: reminder.dueDate, dueTime: reminder.dueTime, today: fireDay, wallTime: fireTime, isDayShown: true)
        return ReminderCopy.notificationBody(due: due)
    }

    private static func pendingReminder(_ request: UNNotificationRequest) -> PendingReminder {
        let content = request.content
        guard let trigger = request.trigger as? UNCalendarNotificationTrigger else {
            return PendingReminder(identifier: request.identifier, title: content.title, body: content.body, components: DateComponents())
        }
        return PendingReminder(identifier: request.identifier, title: content.title, body: content.body, components: trigger.dateComponents)
    }

    private func taskKey(of identifier: String) -> TaskKey? {
        if let snoozed = ReminderIdentifier.snoozedKey(of: identifier) { return snoozed }
        return model.reminderPlan.reminders.first { $0.identifier == identifier }?.key
    }

    private func respond(_ response: ReminderResponse) async {
        guard let key = taskKey(of: response.identifier) else { return }
        if response.action == doneActionIdentifier { return await model.complete(task: key) }
        guard response.action == snoozeActionIdentifier else { return }
        let identifier = ReminderIdentifier.snooze(key: key)
        let content = content(title: response.title, body: response.body, identifier: identifier)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: snoozeInterval, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let content = response.notification.request.content
        let reminderResponse = ReminderResponse(
            action: response.actionIdentifier,
            identifier: response.notification.request.identifier,
            title: content.title,
            body: content.body
        )
        await respond(reminderResponse)
    }
}

private extension NotificationAccess {
    init(_ status: UNAuthorizationStatus) {
        switch status {
        case .authorized, .provisional, .ephemeral: self = .allowed
        case .notDetermined: self = .notAsked
        case .denied: self = .denied
        @unknown default: self = .denied
        }
    }
}
