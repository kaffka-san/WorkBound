import Foundation
import WidgetKit
import WorkBoundShared

final class PersistenceManager {
    private let defaults: UserDefaults
    private let stateKey = WorkBoundStorage.appStateKey
    private let settingsKey = "workbound.userSettings"
    private let lastAutoStartDayKey = "workbound.lastAutoStartDay"

    init(defaults: UserDefaults? = nil) {
        if let suite = UserDefaults(suiteName: WorkBoundStorage.appGroupSuiteName) {
            Self.migrateFromStandardIfNeeded(into: suite)
            self.defaults = suite
        } else if let d = defaults {
            self.defaults = d
        } else {
            self.defaults = .standard
        }
    }

    /// One-time copy from `UserDefaults.standard` after enabling the app group.
    private static func migrateFromStandardIfNeeded(into suite: UserDefaults) {
        let standard = UserDefaults.standard
        if suite.data(forKey: WorkBoundStorage.appStateKey) == nil,
           let data = standard.data(forKey: WorkBoundStorage.appStateKey) {
            suite.set(data, forKey: WorkBoundStorage.appStateKey)
        }
        let settingsKey = "workbound.userSettings"
        if suite.data(forKey: settingsKey) == nil,
           let data = standard.data(forKey: settingsKey) {
            suite.set(data, forKey: settingsKey)
        }
        let dayKey = "workbound.lastAutoStartDay"
        if suite.string(forKey: dayKey) == nil,
           let day = standard.string(forKey: dayKey) {
            suite.set(day, forKey: dayKey)
        }
    }

    func loadState() -> AppState {
        guard let data = defaults.data(forKey: stateKey),
              let decoded = try? JSONDecoder().decode(AppState.self, from: data) else {
            return AppState(workplace: nil, activeSession: nil)
        }
        return decoded
    }

    func saveState(_ state: AppState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: stateKey)
        WidgetCenter.shared.reloadTimelines(ofKind: "WorkBoundStatusWidget")
    }

    func loadSettings() -> UserSettings {
        guard let data = defaults.data(forKey: settingsKey),
              let decoded = try? JSONDecoder().decode(UserSettings.self, from: data) else {
            return .default
        }
        return decoded
    }

    func saveSettings(_ settings: UserSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: settingsKey)
    }

    func lastAutoStartCalendarDay() -> String? {
        defaults.string(forKey: lastAutoStartDayKey)
    }

    func setLastAutoStartCalendarDay(_ day: String) {
        defaults.set(day, forKey: lastAutoStartDayKey)
    }

    func clearLastAutoStartCalendarDay() {
        defaults.removeObject(forKey: lastAutoStartDayKey)
    }
}
