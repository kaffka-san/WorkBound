import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    @State private var settings: UserSettings = .default

    var body: some View {
        NavigationStack {
            ZStack {
                CuteScreenBackground()
                Form {
                    Section("Location") {
                        LabeledContent("Authorization") {
                            Text(locationAuthLabel)
                                .foregroundStyle(CuteTheme.textSecondary)
                                .font(.system(.subheadline, design: .default).weight(.medium))
                        }
                        Button("Request location access") {
                            appModel.locationManager.requestWhenInUse()
                            appModel.locationManager.requestAlwaysIfNeeded()
                        }
                        .font(.system(.body, design: .default).weight(.semibold))
                        if let err = appModel.locationManager.lastError {
                            Text(err)
                                .font(.system(.caption, design: .default))
                                .foregroundStyle(CuteTheme.overtime)
                        }
                    }
                    Section("Workday") {
                        Picker("Planned length", selection: $settings.plannedWorkHours) {
                            ForEach(Self.workHourChoices, id: \.self) { hours in
                                Text(Self.formatWorkHours(hours)).tag(hours)
                            }
                        }
                    }
                    Section("Notifications") {
                        LabeledContent("Status") {
                            Text(notificationAuthLabel)
                                .foregroundStyle(CuteTheme.textSecondary)
                                .font(.system(.subheadline, design: .default).weight(.medium))
                        }
                        Button("Enable notifications") {
                            Task {
                                _ = await appModel.notificationManager.requestAuthorization()
                            }
                        }
                        .font(.system(.body, design: .default).weight(.semibold))
                        Toggle("30 minutes before end", isOn: $settings.notify30MinBefore)
                        Toggle("10 minutes before end", isOn: $settings.notify10MinBefore)
                        Toggle("At end of workday", isOn: $settings.notifyAtEnd)
                        Toggle("Overtime reminders", isOn: $settings.overtimeReminderEnabled)
                        Picker("Overtime interval", selection: $settings.overtimeReminderIntervalMinutes) {
                            Text("30 minutes").tag(30)
                            Text("60 minutes").tag(60)
                        }
                        .disabled(!settings.overtimeReminderEnabled)
                    }
                    Section {
                        Text("Background geofencing works best with “Always” location access. You can still use manual start if you prefer “When In Use” only.")
                            .font(.system(.footnote, design: .default))
                            .foregroundStyle(CuteTheme.textSecondary)
                    }
                }
                .scrollContentBackground(.hidden)
                .tint(CuteTheme.accentDeep)
            }
            .navigationTitle("SETTINGS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CuteTheme.accentMuted.opacity(0.6), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("DONE") {
                        dismiss()
                    }
                    .font(.system(.body, design: .default).weight(.heavy))
                    .foregroundStyle(CuteTheme.textPrimary)
                }
            }
            .onAppear {
                settings = appModel.sessionManager.settings
            }
            .onChange(of: settings) { _, new in
                appModel.sessionManager.updateSettings(new)
            }
        }
        .tint(CuteTheme.accentDeep)
    }

    private static let workHourChoices: [Double] = Array(stride(from: 4.0, through: 12.0, by: 0.5))

    private static func formatWorkHours(_ hours: Double) -> String {
        let frac = hours.truncatingRemainder(dividingBy: 1)
        if abs(frac) < 0.01 {
            return "\(Int(hours)) hours"
        }
        return String(format: "%.1f hours", hours)
    }

    private var locationAuthLabel: String {
        switch appModel.locationManager.authorizationStatus {
        case .notDetermined: return "Not determined"
        case .restricted: return "Restricted"
        case .denied: return "Denied"
        case .authorizedAlways: return "Always"
        case .authorizedWhenInUse: return "When In Use"
        @unknown default: return "Unknown"
        }
    }

    private var notificationAuthLabel: String {
        switch appModel.notificationManager.authorizationStatus {
        case .notDetermined: return "Not determined"
        case .denied: return "Denied"
        case .authorized: return "Authorized"
        case .provisional: return "Provisional"
        case .ephemeral: return "Ephemeral"
        @unknown default: return "Unknown"
        }
    }
}
