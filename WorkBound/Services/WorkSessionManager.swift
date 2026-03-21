import Combine
import Foundation
import WorkBoundShared

@MainActor
final class WorkSessionManager: ObservableObject {
    static let workdayDuration: TimeInterval = 8 * 60 * 60

    @Published private(set) var state: AppState
    @Published private(set) var settings: UserSettings

    private let persistence: PersistenceManager
    private let notificationManager: NotificationManager
    private let onSessionStarted: (WorkSession) -> Void
    private let onSessionEnded: () -> Void

    init(
        persistence: PersistenceManager,
        notificationManager: NotificationManager,
        onSessionStarted: @escaping (WorkSession) -> Void,
        onSessionEnded: @escaping () -> Void
    ) {
        self.persistence = persistence
        self.notificationManager = notificationManager
        self.state = persistence.loadState()
        self.settings = persistence.loadSettings()
        self.onSessionStarted = onSessionStarted
        self.onSessionEnded = onSessionEnded
    }

    func updateSettings(_ settings: UserSettings) {
        self.settings = settings
        persistence.saveSettings(settings)
        if let session = state.activeSession {
            notificationManager.rescheduleForActiveSession(session, settings: settings)
        }
    }

    func startManualSession() {
        guard state.activeSession == nil else { return }
        let now = Date()
        let session = WorkSession(
            id: UUID(),
            startDate: now,
            plannedEndDate: now.addingTimeInterval(Self.workdayDuration),
            source: .manual,
            endDate: nil
        )
        state.activeSession = session
        persistence.saveState(state)
        onSessionStarted(session)
    }

    func startAutomaticSessionIfAllowed() {
        guard state.activeSession == nil else { return }
        let today = Self.calendarDayString(for: Date())
        if persistence.lastAutoStartCalendarDay() == today { return }
        startAutomaticSession()
    }

    private func startAutomaticSession() {
        let now = Date()
        let session = WorkSession(
            id: UUID(),
            startDate: now,
            plannedEndDate: now.addingTimeInterval(Self.workdayDuration),
            source: .automatic,
            endDate: nil
        )
        state.activeSession = session
        persistence.saveState(state)
        persistence.setLastAutoStartCalendarDay(Self.calendarDayString(for: now))
        onSessionStarted(session)
    }

    func stopSession() {
        guard var session = state.activeSession else { return }
        session.endDate = Date()
        state.activeSession = nil
        persistence.saveState(state)
        onSessionEnded()
    }

    func resetSession() {
        guard state.activeSession != nil else { return }
        state.activeSession = nil
        persistence.saveState(state)
        persistence.clearLastAutoStartCalendarDay()
        onSessionEnded()
    }

    func reloadFromDisk() {
        state = persistence.loadState()
        settings = persistence.loadSettings()
    }

    func setWorkplace(_ workplace: Workplace?) {
        state.workplace = workplace
        persistence.saveState(state)
    }

    func remainingTime(from date: Date = Date()) -> TimeInterval? {
        guard let session = state.activeSession else { return nil }
        return session.plannedEndDate.timeIntervalSince(date)
    }

    func overtimeDuration(from date: Date = Date()) -> TimeInterval? {
        guard let session = state.activeSession else { return nil }
        let remaining = session.plannedEndDate.timeIntervalSince(date)
        return remaining < 0 ? -remaining : nil
    }

    func isOvertime(at date: Date = Date()) -> Bool {
        guard let session = state.activeSession else { return false }
        return date > session.plannedEndDate
    }

    static func calendarDayString(for date: Date) -> String {
        var cal = Calendar.current
        cal.timeZone = .current
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }
}
