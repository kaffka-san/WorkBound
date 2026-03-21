import SwiftUI
import WidgetKit
import WorkBoundShared

struct WorkBoundWidgetEntry: TimelineEntry {
    let date: Date
    let state: AppState?
}

struct WorkBoundTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> WorkBoundWidgetEntry {
        WorkBoundWidgetEntry(
            date: Date(),
            state: AppState(
                workplace: Workplace(latitude: 0, longitude: 0, radius: 100, name: "Office"),
                activeSession: WorkSession(
                    id: UUID(),
                    startDate: Date(),
                    plannedEndDate: Date().addingTimeInterval(3 * 3600),
                    source: .manual,
                    endDate: nil
                )
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (WorkBoundWidgetEntry) -> Void) {
        completion(WorkBoundWidgetEntry(date: Date(), state: loadAppState()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WorkBoundWidgetEntry>) -> Void) {
        let now = Date()
        let state = loadAppState()
        let entry = WorkBoundWidgetEntry(date: now, state: state)
        let interval: TimeInterval = state?.activeSession != nil ? 60 : 3600
        let next = now.addingTimeInterval(interval)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadAppState() -> AppState? {
        guard let suite = UserDefaults(suiteName: WorkBoundStorage.appGroupSuiteName),
              let data = suite.data(forKey: WorkBoundStorage.appStateKey),
              let decoded = try? JSONDecoder().decode(AppState.self, from: data) else {
            return nil
        }
        return decoded
    }
}

struct WorkBoundStatusWidget: Widget {
    let kind: String = "WorkBoundStatusWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WorkBoundTimelineProvider()) { entry in
            WorkBoundStatusWidgetView(entry: entry)
        }
        .configurationDisplayName("WorkBound")
        .description("Time remaining in your 8-hour workday.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct WorkBoundStatusWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: WorkBoundWidgetEntry

    private static func formatHM(_ interval: TimeInterval) -> String {
        let sec = Int(max(0, interval))
        let h = sec / 3600
        let m = (sec % 3600) / 60
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m"
    }

    var body: some View {
        switch family {
        case .systemMedium:
            mediumLayout
        default:
            smallLayout
        }
    }

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
                Text("WorkBound")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(WorkBoundAppearance.textSecondary)
            if let session = entry.state?.activeSession {
                if entry.date > session.plannedEndDate {
                    Text("Overtime")
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(WorkBoundAppearance.overtime)
                    Text(Self.formatHM(entry.date.timeIntervalSince(session.plannedEndDate)) + " over")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text(session.plannedEndDate, style: .timer)
                        .font(.system(.title2, design: .rounded).weight(.semibold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [WorkBoundAppearance.accentDeep, WorkBoundAppearance.accent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .monospacedDigit()
                    Text("Time left")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                }
            } else {
                Text("No session")
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(WorkBoundAppearance.textSecondary)
                Text("Open app to start")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(WorkBoundAppearance.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [WorkBoundAppearance.backgroundTop, WorkBoundAppearance.accent.opacity(0.35)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var mediumLayout: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundStyle(WorkBoundAppearance.accentDeep)
                    Text("WorkBound")
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                }
                .foregroundStyle(WorkBoundAppearance.textSecondary)
                if let session = entry.state?.activeSession {
                    if entry.date > session.plannedEndDate {
                        Text("Overtime")
                            .font(.system(.title2, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.overtime)
                        Text(Self.formatHM(entry.date.timeIntervalSince(session.plannedEndDate)) + " over goal")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text(session.plannedEndDate, style: .timer)
                            .font(.system(.title, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.accentDeep)
                            .monospacedDigit()
                        Text("Time left today")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.textSecondary)
                    }
                } else {
                    Text("No active session")
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                    Text("Tap the app to start your workday.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                }
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 4) {
                if let session = entry.state?.activeSession {
                    Text("Leave by")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                    Text(session.plannedEndDate, style: .time)
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(WorkBoundAppearance.accentDeep)
                }
                if let name = entry.state?.workplace?.name, !name.isEmpty {
                    Text(name)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                        .lineLimit(2)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [WorkBoundAppearance.backgroundTop, WorkBoundAppearance.accent.opacity(0.35)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

#Preview(as: .systemSmall) {
    WorkBoundStatusWidget()
} timeline: {
    WorkBoundWidgetEntry(date: .now, state: nil)
    WorkBoundWidgetEntry(
        date: .now,
        state: AppState(
            workplace: Workplace(latitude: 0, longitude: 0, radius: 100, name: "HQ"),
            activeSession: WorkSession(
                id: UUID(),
                startDate: Date(),
                plannedEndDate: Date().addingTimeInterval(2 * 3600 + 14 * 60),
                source: .manual,
                endDate: nil
            )
        )
    )
}
