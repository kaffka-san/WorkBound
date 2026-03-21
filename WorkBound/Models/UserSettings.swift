import Foundation

struct UserSettings: Codable, Equatable {
    var notifyOnSessionStart: Bool
    var notify30MinBefore: Bool
    var notify10MinBefore: Bool
    var notifyAtEnd: Bool
    var overtimeReminderEnabled: Bool
    /// Minutes between overtime reminders (30 or 60).
    var overtimeReminderIntervalMinutes: Int

    static let `default` = UserSettings(
        notifyOnSessionStart: false,
        notify30MinBefore: true,
        notify10MinBefore: true,
        notifyAtEnd: true,
        overtimeReminderEnabled: false,
        overtimeReminderIntervalMinutes: 60
    )
}
