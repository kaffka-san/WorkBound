import Foundation
import UserNotifications
import WorkBoundShared

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
        Task { await refreshAuthorization() }
    }

    func refreshAuthorization() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorization()
            return granted
        } catch {
            return false
        }
    }

    func cancelAllSessionNotifications() {
        center.removePendingNotificationRequests(withIdentifiers: Self.allIdentifiers)
    }

    func scheduleForSessionStartIfNeeded(_ session: WorkSession, settings: UserSettings) {
        guard settings.notifyOnSessionStart else { return }
        let content = UNMutableNotificationContent()
        content.title = "Work session started"
        content.body = "Your 8-hour workday timer is running."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: Self.idSessionStart, content: content, trigger: trigger)
        center.add(request)
    }

    func rescheduleForActiveSession(_ session: WorkSession, settings: UserSettings) {
        cancelAllSessionNotifications()
        let end = session.plannedEndDate
        let now = Date()

        if settings.notify30MinBefore {
            schedule(identifier: Self.id30m, at: end.addingTimeInterval(-30 * 60), title: "30 minutes left", body: "Time to wrap up soon.", ifAfter: now)
        }
        if settings.notify10MinBefore {
            schedule(identifier: Self.id10m, at: end.addingTimeInterval(-10 * 60), title: "10 minutes left", body: "Almost time to go.", ifAfter: now)
        }
        if settings.notifyAtEnd {
            schedule(identifier: Self.idEnd, at: end, title: "8 hours complete", body: "Your planned workday has ended.", ifAfter: now)
        }
        if settings.overtimeReminderEnabled {
            scheduleOvertimeReminders(from: end, intervalMinutes: settings.overtimeReminderIntervalMinutes)
        }
    }

    private func scheduleOvertimeReminders(from end: Date, intervalMinutes: Int) {
        let interval = TimeInterval(intervalMinutes * 60)
        for i in 1...48 {
            let fire = end.addingTimeInterval(TimeInterval(i) * interval)
            let id = "\(Self.idOvertimePrefix)\(i)"
            schedule(identifier: id, at: fire, title: "Still at work", body: "You've passed your 8-hour goal.", ifAfter: Date())
        }
    }

    private func schedule(identifier: String, at date: Date, title: String, body: String, ifAfter now: Date) {
        guard date > now else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request)
    }

    private static let idSessionStart = "workbound.notify.sessionStart"
    private static let id30m = "workbound.notify.30m"
    private static let id10m = "workbound.notify.10m"
    private static let idEnd = "workbound.notify.end"
    private static let idOvertimePrefix = "workbound.notify.overtime."
    private static var allIdentifiers: [String] {
        var ids = [idSessionStart, id30m, id10m, idEnd]
        ids += (1...48).map { "\(idOvertimePrefix)\($0)" }
        return ids
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
