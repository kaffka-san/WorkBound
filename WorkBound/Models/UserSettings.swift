import Foundation

struct UserSettings: Codable, Equatable {
    var notify30MinBefore: Bool
    var notify10MinBefore: Bool
    var notifyAtEnd: Bool
    var overtimeReminderEnabled: Bool
    /// Minutes between overtime reminders (30 or 60).
    var overtimeReminderIntervalMinutes: Int
    /// Planned workday length in hours (e.g. 8.0).
    var plannedWorkHours: Double

    static let `default` = UserSettings(
        notify30MinBefore: true,
        notify10MinBefore: true,
        notifyAtEnd: true,
        overtimeReminderEnabled: false,
        overtimeReminderIntervalMinutes: 60,
        plannedWorkHours: 8
    )

    enum CodingKeys: String, CodingKey {
        case notifyOnSessionStart
        case notify30MinBefore
        case notify10MinBefore
        case notifyAtEnd
        case overtimeReminderEnabled
        case overtimeReminderIntervalMinutes
        case plannedWorkHours
    }

    init(
        notify30MinBefore: Bool,
        notify10MinBefore: Bool,
        notifyAtEnd: Bool,
        overtimeReminderEnabled: Bool,
        overtimeReminderIntervalMinutes: Int,
        plannedWorkHours: Double
    ) {
        self.notify30MinBefore = notify30MinBefore
        self.notify10MinBefore = notify10MinBefore
        self.notifyAtEnd = notifyAtEnd
        self.overtimeReminderEnabled = overtimeReminderEnabled
        self.overtimeReminderIntervalMinutes = overtimeReminderIntervalMinutes
        self.plannedWorkHours = plannedWorkHours
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        _ = try c.decodeIfPresent(Bool.self, forKey: .notifyOnSessionStart)
        notify30MinBefore = try c.decodeIfPresent(Bool.self, forKey: .notify30MinBefore) ?? true
        notify10MinBefore = try c.decodeIfPresent(Bool.self, forKey: .notify10MinBefore) ?? true
        notifyAtEnd = try c.decodeIfPresent(Bool.self, forKey: .notifyAtEnd) ?? true
        overtimeReminderEnabled = try c.decodeIfPresent(Bool.self, forKey: .overtimeReminderEnabled) ?? false
        overtimeReminderIntervalMinutes = try c.decodeIfPresent(Int.self, forKey: .overtimeReminderIntervalMinutes) ?? 60
        plannedWorkHours = try c.decodeIfPresent(Double.self, forKey: .plannedWorkHours) ?? 8
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(notify30MinBefore, forKey: .notify30MinBefore)
        try c.encode(notify10MinBefore, forKey: .notify10MinBefore)
        try c.encode(notifyAtEnd, forKey: .notifyAtEnd)
        try c.encode(overtimeReminderEnabled, forKey: .overtimeReminderEnabled)
        try c.encode(overtimeReminderIntervalMinutes, forKey: .overtimeReminderIntervalMinutes)
        try c.encode(plannedWorkHours, forKey: .plannedWorkHours)
    }
}
