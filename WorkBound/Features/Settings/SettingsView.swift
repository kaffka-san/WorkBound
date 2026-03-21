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
                                .font(.system(.subheadline, design: .rounded))
                        }
                        Button("Request location access") {
                            appModel.locationManager.requestWhenInUse()
                            appModel.locationManager.requestAlwaysIfNeeded()
                        }
                        .font(.system(.body, design: .rounded).weight(.medium))
                        if let err = appModel.locationManager.lastError {
                            Text(err)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(CuteTheme.overtime)
                        }
                    }
                    Section("Notifications") {
                        LabeledContent("Status") {
                            Text(notificationAuthLabel)
                                .foregroundStyle(CuteTheme.textSecondary)
                                .font(.system(.subheadline, design: .rounded))
                        }
                        Button("Enable notifications") {
                            Task {
                                _ = await appModel.notificationManager.requestAuthorization()
                            }
                        }
                        .font(.system(.body, design: .rounded).weight(.medium))
                        Toggle("When session starts", isOn: $settings.notifyOnSessionStart)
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
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(CuteTheme.textSecondary)
                    }
                }
                .scrollContentBackground(.hidden)
                .tint(CuteTheme.accentDeep)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CuteTheme.accentMuted.opacity(0.5), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(CuteTheme.accentDeep)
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
