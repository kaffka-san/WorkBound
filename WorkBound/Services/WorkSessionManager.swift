import Combine
import Foundation
import WorkBoundShared

@MainActor
final class WorkSessionManager: ObservableObject {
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

    func plannedDuration(for settings: UserSettings) -> TimeInterval {
        max(0.5, settings.plannedWorkHours) * 3600
    }

    func startManualSession() {
        guard state.activeSession == nil else { return }
        let now = Date()
        let session = WorkSession(
            id: UUID(),
            startDate: now,
            plannedEndDate: now.addingTimeInterval(plannedDuration(for: settings)),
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
            plannedEndDate: now.addingTimeInterval(plannedDuration(for: settings)),
            source: .automatic,
            endDate: nil
        )
        state.activeSession = session
        persistence.saveState(state)
        persistence.setLastAutoStartCalendarDay(Self.calendarDayString(for: now))
        onSessionStarted(session)
    }

    /// Stops the session and records worked time for the session’s start day.
    func stopSession() {
        guard var session = state.activeSession else { return }
        let end = Date()
        session.endDate = end
        let worked = end.timeIntervalSince(session.startDate)
        let day = Self.calendarDayString(for: session.startDate)
        state.secondsWorkedByCalendarDay[day, default: 0] += worked
        state.activeSession = nil
        persistence.saveState(state)
        onSessionEnded()
    }

    /// Clears the active session without recording time (discard).
    func resetSession() {
        guard state.activeSession != nil else { return }
        state.activeSession = nil
        persistence.saveState(state)
        persistence.clearLastAutoStartCalendarDay()
        onSessionEnded()
    }

    /// Credits time already elapsed in the current session to today, then starts a new session whose **logical** start is `sessionStart` (e.g. you began earlier but only now adjust the timer).
    func restartTimerForToday(sessionStart: Date) {
        guard let old = state.activeSession else { return }
        let now = Date()
        guard sessionStart <= now else { return }
        let startDay = Self.calendarDayString(for: old.startDate)
        let today = Self.calendarDayString(for: now)
        guard startDay == today else { return }
        guard Self.calendarDayString(for: sessionStart) == today else { return }

        let worked = now.timeIntervalSince(old.startDate)
        state.secondsWorkedByCalendarDay[today, default: 0] += worked

        let duration = plannedDuration(for: settings)
        let session = WorkSession(
            id: UUID(),
            startDate: sessionStart,
            plannedEndDate: sessionStart.addingTimeInterval(duration),
            source: old.source,
            endDate: nil
        )
        state.activeSession = session
        persistence.saveState(state)
        onSessionStarted(session)
    }

    /// Days with recorded time in the lookback window, excluding keys in `excludingKeys` (e.g. current week Mon–Fri already shown elsewhere).
    func priorRecordedDays(lookbackDays: Int = 40, excludingKeys: Set<String>) -> [(date: Date, dayKey: String, seconds: TimeInterval)] {
        let cal = Calendar.current
        let now = Date()
        let startOfToday = cal.startOfDay(for: now)
        guard let cutoffDay = cal.date(byAdding: .day, value: -lookbackDays, to: startOfToday) else { return [] }
        var rows: [(Date, String, TimeInterval)] = []
        for (key, secs) in state.secondsWorkedByCalendarDay {
            guard secs > 0, excludingKeys.contains(key) == false,
                  let date = WeekdayWorkCalendar.date(fromDayKey: key) else { continue }
            guard cal.startOfDay(for: date) >= cutoffDay else { continue }
            rows.append((date, key, secs))
        }
        rows.sort { $0.0 > $1.0 }
        return rows.map { (date: $0.0, dayKey: $0.1, seconds: $0.2) }
    }

    func reloadFromDisk() {
        state = persistence.loadState()
        settings = persistence.loadSettings()
    }

    func setWorkplace(_ workplace: Workplace?) {
        state.workplace = workplace
        persistence.saveState(state)
    }

    /// Seconds recorded for `dayKey` plus in-progress time if the active session started that day.
    func secondsWorked(onDayKey dayKey: String, asOf date: Date = Date()) -> TimeInterval {
        var total = state.secondsWorkedByCalendarDay[dayKey] ?? 0
        if let s = state.activeSession, Self.calendarDayString(for: s.startDate) == dayKey {
            total += date.timeIntervalSince(s.startDate)
        }
        return total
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
        WeekdayWorkCalendar.dayKey(for: date)
    }
}
