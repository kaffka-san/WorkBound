import SwiftUI

struct RestartTodaySheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var sessionManager: WorkSessionManager

    @State private var sessionStart: Date = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                CuteScreenBackground()
                VStack(alignment: .leading, spacing: 0) {
                    Text("Set when you actually started working today. Time from your current run is saved to today, then the timer continues from this start time.")
                        .font(.system(.title3, design: .default).weight(.semibold))
                        .foregroundStyle(CuteTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 20)

                    Form {
                        Section {
                            DatePicker(
                                "Started at",
                                selection: $sessionStart,
                                in: todayStart...Date(),
                                displayedComponents: [.hourAndMinute]
                            )
                            .tint(CuteTheme.accentDeep)

                            LabeledContent("Planned end") {
                                Text(plannedEnd, style: .time)
                                    .font(.system(.body, design: .default).weight(.semibold))
                                    .foregroundStyle(CuteTheme.textPrimary)
                            }
                        } header: {
                            Text("Today’s session")
                                .font(.system(.caption, design: .default).weight(.heavy))
                                .foregroundStyle(CuteTheme.textSecondary)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .tint(CuteTheme.accentDeep)
                }
            }
            .navigationTitle("Start time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CuteTheme.accentMuted.opacity(0.6), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("CANCEL") {
                        dismiss()
                    }
                    .font(.system(.body, design: .default).weight(.heavy))
                    .foregroundStyle(CuteTheme.textPrimary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("DONE") {
                        sessionManager.restartTimerForToday(sessionStart: sessionStart)
                        dismiss()
                    }
                    .font(.system(.body, design: .default).weight(.heavy))
                    .foregroundStyle(CuteTheme.textPrimary)
                    .disabled(sessionStart > Date())
                }
            }
            .onAppear {
                if let s = sessionManager.state.activeSession {
                    sessionStart = min(Date(), s.startDate)
                } else {
                    sessionStart = Date()
                }
            }
        }
        .tint(CuteTheme.accentDeep)
    }

    private var todayStart: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var plannedEnd: Date {
        sessionStart.addingTimeInterval(sessionManager.plannedDuration(for: sessionManager.settings))
    }
}
