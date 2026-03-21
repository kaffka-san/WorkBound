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
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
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
        case .systemLarge:
            largeLayout
        case .systemMedium:
            mediumLayout
        default:
            smallLayout
        }
    }

    // MARK: - Small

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
                        .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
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

    // MARK: - Medium (wider timer)

    private var mediumLayout: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "sparkles")
                        .foregroundStyle(WorkBoundAppearance.accentDeep)
                    Text("WorkBound")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                }
                .foregroundStyle(WorkBoundAppearance.textSecondary)

                if let session = entry.state?.activeSession {
                    if entry.date > session.plannedEndDate {
                        Text("Overtime")
                            .font(.system(.title, design: .rounded).weight(.bold))
                            .foregroundStyle(WorkBoundAppearance.overtime)
                        Text(Self.formatHM(entry.date.timeIntervalSince(session.plannedEndDate)) + " over")
                            .font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                    } else {
                        Text(session.plannedEndDate, style: .timer)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.35)
                        Text("left today")
                            .font(.system(.caption, design: .rounded).weight(.medium))
                            .foregroundStyle(WorkBoundAppearance.textSecondary)
                    }
                } else {
                    Text("No session")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let session = entry.state?.activeSession {
                VStack(alignment: .trailing, spacing: 6) {
                    Text("Leave")
                        .font(.system(.caption2, design: .rounded).weight(.semibold))
                        .foregroundStyle(WorkBoundAppearance.textSecondary)
                    Text(session.plannedEndDate, style: .time)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(WorkBoundAppearance.accentDeep)
                    if let name = entry.state?.workplace?.name, !name.isEmpty {
                        Text(name)
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .containerBackground(for: .widget) {
            ZStack {
                LinearGradient(
                    colors: [WorkBoundAppearance.backgroundTop, WorkBoundAppearance.accent.opacity(0.28)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(WorkBoundAppearance.liveSurface.opacity(0.5))
                    .padding(4)
            }
        }
    }

    // MARK: - Large (hero timer)

    private var largeLayout: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .font(.headline)
                    .foregroundStyle(WorkBoundAppearance.accentDeep)
                Text("WorkBound")
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                Spacer()
            }
            .padding(.bottom, 12)

            if let session = entry.state?.activeSession {
                Spacer(minLength: 8)

                VStack(spacing: 14) {
                    if entry.date > session.plannedEndDate {
                        Text("Overtime")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                        Text(Self.formatHM(entry.date.timeIntervalSince(session.plannedEndDate)))
                            .font(.system(size: 56, weight: .heavy, design: .rounded))
                            .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                            .minimumScaleFactor(0.25)
                            .lineLimit(1)
                        Text("past your goal")
                            .font(.system(.subheadline, design: .rounded).weight(.medium))
                            .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                    } else {
                        Text("Time remaining")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .foregroundStyle(WorkBoundAppearance.liveTextSecondary)

                        Text(session.plannedEndDate, style: .timer)
                            .font(.system(size: 64, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        WorkBoundAppearance.liveTextPrimary,
                                        WorkBoundAppearance.accentDeep
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.2)

                        HStack(spacing: 8) {
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title3)
                                .foregroundStyle(WorkBoundAppearance.accentDeep)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Leave by")
                                    .font(.system(.caption, design: .rounded).weight(.medium))
                                    .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                                Text(session.plannedEndDate, style: .time)
                                    .font(.system(.title3, design: .rounded).weight(.bold))
                                    .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                            }
                        }
                        .padding(.top, 4)

                        if let name = entry.state?.workplace?.name, !name.isEmpty {
                            Text(name)
                                .font(.system(.footnote, design: .rounded).weight(.medium))
                                .foregroundStyle(WorkBoundAppearance.textSecondary)
                                .padding(.top, 6)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 22)
                .padding(.horizontal, 18)
                .background {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    WorkBoundAppearance.liveSurface,
                                    WorkBoundAppearance.liveSurfaceStrong
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(WorkBoundAppearance.accentDeep.opacity(0.2), lineWidth: 1.5)
                }

                Spacer(minLength: 8)
            } else {
                Spacer()
                VStack(spacing: 10) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(WorkBoundAppearance.accentDeep.opacity(0.8))
                    Text("No session yet")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(WorkBoundAppearance.liveTextPrimary)
                    Text("Open WorkBound to start")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(WorkBoundAppearance.liveTextSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(WorkBoundAppearance.liveSurface)
                }
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    WorkBoundAppearance.backgroundTop,
                    WorkBoundAppearance.accent.opacity(0.4)
                ],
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
}

#Preview(as: .systemLarge) {
    WorkBoundStatusWidget()
} timeline: {
    WorkBoundWidgetEntry(
        date: .now,
        state: AppState(
            workplace: Workplace(latitude: 0, longitude: 0, radius: 100, name: "Studio"),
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
