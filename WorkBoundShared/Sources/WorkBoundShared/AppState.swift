import Foundation

public struct AppState: Codable, Equatable, Sendable {
    public var workplace: Workplace?
    public var activeSession: WorkSession?
    /// Total seconds worked per calendar day (`"y-m-d"` keys), excluding the in-flight active session until it ends (or is merged on restart).
    public var secondsWorkedByCalendarDay: [String: Double]

    enum CodingKeys: String, CodingKey {
        case workplace
        case activeSession
        case secondsWorkedByCalendarDay
    }

    public init(workplace: Workplace?, activeSession: WorkSession?, secondsWorkedByCalendarDay: [String: Double] = [:]) {
        self.workplace = workplace
        self.activeSession = activeSession
        self.secondsWorkedByCalendarDay = secondsWorkedByCalendarDay
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        workplace = try c.decodeIfPresent(Workplace.self, forKey: .workplace)
        activeSession = try c.decodeIfPresent(WorkSession.self, forKey: .activeSession)
        secondsWorkedByCalendarDay = try c.decodeIfPresent([String: Double].self, forKey: .secondsWorkedByCalendarDay) ?? [:]
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(workplace, forKey: .workplace)
        try c.encodeIfPresent(activeSession, forKey: .activeSession)
        try c.encode(secondsWorkedByCalendarDay, forKey: .secondsWorkedByCalendarDay)
    }
}
