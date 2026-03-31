import SwiftUI
import WorkBoundShared

struct WeekWorkDetailView: View {
    @EnvironmentObject private var sessionManager: WorkSessionManager

    private var weekDays: [(date: Date, weekdaySymbol: String)] {
        WeekdayWorkCalendar.mondayThroughFriday(containing: Date())
    }

    private var currentWeekDayKeys: Set<String> {
        Set(weekDays.map { WeekdayWorkCalendar.dayKey(for: $0.date) })
    }

    private var priorDays: [(date: Date, dayKey: String, seconds: TimeInterval)] {
        sessionManager.priorRecordedDays(lookbackDays: 40, excludingKeys: currentWeekDayKeys)
    }

    private static let historyDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    var body: some View {
        ZStack {
            CuteScreenBackground()
            List {
                Section {
                    ForEach(Array(weekDays.enumerated()), id: \.offset) { _, item in
                        let key = WeekdayWorkCalendar.dayKey(for: item.date)
                        let secs = sessionManager.secondsWorked(onDayKey: key)
                        HStack {
                            Text(item.weekdaySymbol)
                                .font(.system(.body, design: .default).weight(.semibold))
                                .foregroundStyle(CuteTheme.textPrimary)
                                .frame(width: 52, alignment: .leading)
                            Spacer()
                            Text(formatDuration(secs))
                                .font(.system(.body, design: .default).weight(.heavy).monospacedDigit())
                                .foregroundStyle(CuteTheme.textPrimary)
                        }
                        .listRowBackground(Color.white.opacity(0.55))
                    }
                } header: {
                    Text("This week (Mon–Fri)")
                        .font(.system(.caption, design: .default).weight(.heavy))
                        .foregroundStyle(CuteTheme.textSecondary)
                }

                Section {
                    if priorDays.isEmpty {
                        Text("No earlier days with recorded time in the last ~40 days. Stopped sessions from last month appear here once you have history.")
                            .font(.system(.footnote, design: .default))
                            .foregroundStyle(CuteTheme.textSecondary)
                            .listRowBackground(Color.white.opacity(0.35))
                    } else {
                        ForEach(priorDays, id: \.dayKey) { row in
                            HStack {
                                Text(Self.historyDateFormatter.string(from: row.date))
                                    .font(.system(.body, design: .default).weight(.semibold))
                                    .foregroundStyle(CuteTheme.textPrimary)
                                Spacer()
                                Text(formatDuration(row.seconds))
                                    .font(.system(.body, design: .default).weight(.heavy).monospacedDigit())
                                    .foregroundStyle(CuteTheme.textPrimary)
                            }
                            .listRowBackground(Color.white.opacity(0.55))
                        }
                    }
                } header: {
                    Text("Earlier (about the last month)")
                        .font(.system(.caption, design: .default).weight(.heavy))
                        .foregroundStyle(CuteTheme.textSecondary)
                }

                Section {
                    Text("Time is added when you tap Stop. Restart for today opens a sheet so you can set when the new run started (e.g. you began hours ago).")
                        .font(.system(.footnote, design: .default))
                        .foregroundStyle(CuteTheme.textSecondary)
                }
                .listRowBackground(Color.clear)
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Time at work")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CuteTheme.accentMuted.opacity(0.6), for: .navigationBar)
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let sec = Int(max(0, seconds))
        let h = sec / 3600
        let m = (sec % 3600) / 60
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m"
    }
}

#Preview {
    NavigationStack {
        WeekWorkDetailView()
            .environmentObject(WorkSessionManager(
                persistence: PersistenceManager(),
                notificationManager: NotificationManager(),
                onSessionStarted: { _ in },
                onSessionEnded: {}
            ))
    }
}
