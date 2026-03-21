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
        completion(Timeline(entries: [entry], policy: .after(now.addingTimeInterval(interval))))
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
        .description("Workday timer on your home screen.")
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

    private var lavenderBG: some View {
        LinearGradient(
            colors: [WorkBoundAppearance.lavender, WorkBoundAppearance.lavenderDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: Small — black disc + white type

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("WORKBOUND")
                .font(.system(size: 10, weight: .heavy, design: .default))
                .tracking(1)
                .foregroundStyle(WorkBoundAppearance.textOnLavender)
            Spacer(minLength: 0)
            timerDisc(diameter: 108, showsLabel: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .containerBackground(for: .widget) { lavenderBG }
    }

    // MARK: Medium

    private var mediumLayout: some View {
        HStack(spacing: 16) {
            timerDisc(diameter: 120, showsLabel: true)
            VStack(alignment: .leading, spacing: 6) {
                Text("WORKBOUND")
                    .font(.system(size: 11, weight: .heavy, design: .default))
                    .tracking(1.2)
                    .foregroundStyle(WorkBoundAppearance.textOnLavender)
                if let name = entry.state?.workplace?.name, !name.isEmpty {
                    Text(name)
                        .font(.system(.caption, design: .default).weight(.bold))
                        .foregroundStyle(WorkBoundAppearance.textOnLavender)
                        .lineLimit(2)
                }
                if let s = entry.state?.activeSession {
                    Text("Leave \(s.plannedEndDate, style: .time)")
                        .font(.system(.caption2, design: .default).weight(.heavy))
                        .foregroundStyle(WorkBoundAppearance.textMutedOnLavender)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .containerBackground(for: .widget) { lavenderBG }
    }

    // MARK: Large — hero disc + weekly bars

    private var largeLayout: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("WORKBOUND")
                .font(.system(size: 13, weight: .heavy, design: .default))
                .tracking(2)
                .foregroundStyle(WorkBoundAppearance.textOnLavender)

            timerDisc(diameter: 200, showsLabel: true)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 10) {
                Text("THIS WEEK")
                    .font(.system(size: 11, weight: .heavy, design: .default))
                    .tracking(1.2)
                    .foregroundStyle(Color.white.opacity(0.95))
                HStack(alignment: .bottom, spacing: 8) {
                    let heights: [CGFloat] = [0.35, 0.55, 0.42, 0.92, 0.5, 0.68, 0.48]
                    ForEach(0..<7, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(i % 2 == 0 ? WorkBoundAppearance.purpleBarLight : WorkBoundAppearance.purpleBarDark)
                            .frame(width: 22, height: 56 * heights[i])
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(WorkBoundAppearance.surfaceBlack)
            }
        }
        .padding(16)
        .containerBackground(for: .widget) { lavenderBG }
    }

    @ViewBuilder
    private func timerDisc(diameter: CGFloat, showsLabel: Bool) -> some View {
        let session = entry.state?.activeSession
        ZStack {
            Circle()
                .fill(WorkBoundAppearance.surfaceBlack)
                .frame(width: diameter, height: diameter)
                .shadow(color: Color.black.opacity(0.2), radius: 10, y: 6)

            if let session {
                if entry.date > session.plannedEndDate {
                    VStack(spacing: 4) {
                        Text("OT")
                            .font(.system(size: 11, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                        Text(Self.formatHM(entry.date.timeIntervalSince(session.plannedEndDate)))
                            .font(.system(size: diameter * 0.14, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                            .minimumScaleFactor(0.4)
                    }
                } else {
                    VStack(spacing: 6) {
                        if showsLabel {
                            Text("WORKDAY")
                                .font(.system(size: max(9, diameter * 0.06), weight: .heavy, design: .default))
                                .tracking(1.5)
                                .foregroundStyle(Color.white.opacity(0.55))
                        }
                        Text(session.plannedEndDate, style: .timer)
                            .font(.system(size: diameter * 0.2, weight: .heavy, design: .default))
                            .foregroundStyle(WorkBoundAppearance.liveOnBlackPrimary)
                            .monospacedDigit()
                            .minimumScaleFactor(0.35)
                            .lineLimit(1)
                    }
                    .padding(diameter * 0.08)
                }
            } else {
                Text("READY")
                    .font(.system(size: diameter * 0.12, weight: .heavy, design: .default))
                    .foregroundStyle(Color.white.opacity(0.4))
            }
        }
    }
}

#Preview(as: .systemSmall) {
    WorkBoundStatusWidget()
} timeline: {
    WorkBoundWidgetEntry(date: .now, state: nil)
}
