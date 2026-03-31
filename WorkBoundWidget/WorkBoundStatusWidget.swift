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
                ),
                secondsWorkedByCalendarDay: [:]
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

    private var session: WorkSession? { entry.state?.activeSession }
    private var workplaceName: String {
        let n = entry.state?.workplace?.name ?? ""
        return n.isEmpty ? "Not set" : n
    }

    private var leaveTimeString: String? {
        guard let s = session else { return nil }
        return s.plannedEndDate.formatted(date: .omitted, time: .shortened)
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

    // MARK: - Small — single column, all rows scale to fit (~155×155)

    private var smallLayout: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 6) {
                Text("WORKBOUND")
                    .font(.system(size: 9, weight: .heavy, design: .default))
                    .tracking(1.2)
                    .foregroundStyle(WorkBoundAppearance.textOnLavender)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 2)
                Circle()
                    .fill(WorkBoundAppearance.purpleAccent)
                    .frame(width: 6, height: 6)
            }

            if session != nil {
                Text("TIME LEFT")
                    .font(.system(size: 8, weight: .heavy, design: .default))
                    .tracking(1)
                    .foregroundStyle(WorkBoundAppearance.textMutedOnLavender)
                    .padding(.top, 6)
            }

            timerReading(onDark: false, timerSize: 30, showUpperLabel: false)
                .padding(.top, session != nil ? 4 : 8)
                .layoutPriority(1)

            Spacer(minLength: 4)

            VStack(alignment: .leading, spacing: 4) {
                Capsule()
                    .fill(WorkBoundAppearance.surfaceBlack)
                    .frame(width: 44, height: 4)

                if let leave = leaveTimeString {
                    compactLabelRow(label: "LEAVE", value: leave)
                }
                compactLabelRow(label: "PLACE", value: workplaceName)
            }
        }
        .padding(10)
        .containerBackground(for: .widget) { lavenderBG }
    }

    // MARK: - Medium — horizontal split so height stays within ~169pt

    private var mediumLayout: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(WorkBoundAppearance.surfaceBlack)
                timerReading(onDark: true, timerSize: 34, showUpperLabel: true)
                    .padding(10)
            }
            .frame(width: 148)
            .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text("WORKBOUND")
                        .font(.system(size: 10, weight: .heavy, design: .default))
                        .tracking(1.2)
                        .foregroundStyle(WorkBoundAppearance.textOnLavender)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Image(systemName: "timer")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(WorkBoundAppearance.surfaceBlack))
                }

                Spacer(minLength: 6)

                mediumInfoBlock(title: "WORKPLACE", value: workplaceName)

                if let leave = leaveTimeString {
                    mediumInfoBlock(title: "LEAVE BY", value: leave)
                        .padding(.top, 6)
                } else {
                    mediumInfoBlock(title: "SESSION", value: "—")
                        .padding(.top, 6)
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(12)
        .containerBackground(for: .widget) { lavenderBG }
    }

    // MARK: - Large — room for masthead + timer + two tiles

    private var largeLayout: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("WORKBOUND")
                    .font(.system(size: 13, weight: .heavy, design: .default))
                    .tracking(1.6)
                    .foregroundStyle(WorkBoundAppearance.textOnLavender)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Text("WORKDAY TIMER")
                    .font(.system(size: 9, weight: .heavy, design: .default))
                    .tracking(1.2)
                    .foregroundStyle(WorkBoundAppearance.textMutedOnLavender)
                    .lineLimit(1)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(WorkBoundAppearance.surfaceBlack)
                timerReading(onDark: true, timerSize: 46, showUpperLabel: true)
                    .padding(16)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 112, maxHeight: 128)
            .padding(.top, 10)

            HStack(alignment: .top, spacing: 8) {
                largeTile(
                    title: "WORKPLACE",
                    value: workplaceName,
                    accent: WorkBoundAppearance.purpleBarLight
                )
                if let leave = leaveTimeString {
                    largeTile(
                        title: "LEAVE BY",
                        value: leave,
                        accent: WorkBoundAppearance.purpleBarDark
                    )
                } else {
                    largeTile(
                        title: "SESSION",
                        value: "Tap app to start",
                        accent: WorkBoundAppearance.purpleBarDark
                    )
                }
            }
            .padding(.top, 10)

            Spacer(minLength: 0)
        }
        .padding(12)
        .containerBackground(for: .widget) { lavenderBG }
    }

    private func compactLabelRow(label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(label)
                .font(.system(size: 8, weight: .heavy, design: .default))
                .foregroundStyle(WorkBoundAppearance.textMutedOnLavender)
            Text(value)
                .font(.system(size: 11, weight: .heavy, design: .default))
                .foregroundStyle(WorkBoundAppearance.textOnLavender)
                .lineLimit(2)
                .minimumScaleFactor(0.65)
        }
    }

    private func mediumInfoBlock(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 7, weight: .heavy, design: .default))
                .tracking(0.6)
                .foregroundStyle(WorkBoundAppearance.textMutedOnLavender)
            Text(value)
                .font(.system(size: 11, weight: .heavy, design: .default))
                .foregroundStyle(WorkBoundAppearance.textOnLavender)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(WorkBoundAppearance.surfaceWhite)
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.black.opacity(0.1), lineWidth: 1)
                }
        }
    }

    private func largeTile(title: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(accent)
                    .frame(width: 3, height: 14)
                Text(title)
                    .font(.system(size: 9, weight: .heavy, design: .default))
                    .tracking(0.8)
                    .foregroundStyle(WorkBoundAppearance.textMutedOnLavender)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            Text(value)
                .font(.system(size: 15, weight: .heavy, design: .default))
                .foregroundStyle(WorkBoundAppearance.textOnLavender)
                .lineLimit(4)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(WorkBoundAppearance.surfaceWhite)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(0.1), lineWidth: 1)
                }
        }
    }

    @ViewBuilder
    private func timerReading(onDark: Bool, timerSize: CGFloat, showUpperLabel: Bool) -> some View {
        let primary = onDark ? WorkBoundAppearance.liveOnBlackPrimary : WorkBoundAppearance.textOnLavender
        let muted = onDark ? Color.white.opacity(0.55) : WorkBoundAppearance.textMutedOnLavender

        if let session {
            if entry.date > session.plannedEndDate {
                VStack(spacing: 4) {
                    if showUpperLabel {
                        Text("OVERTIME")
                            .font(.system(size: max(9, timerSize * 0.26), weight: .heavy, design: .default))
                            .tracking(1)
                            .foregroundStyle(WorkBoundAppearance.liveOvertimeText.opacity(onDark ? 1 : 0.95))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Text(Self.formatHM(entry.date.timeIntervalSince(session.plannedEndDate)))
                        .font(.system(size: timerSize, weight: .black, design: .default))
                        .foregroundStyle(WorkBoundAppearance.liveOvertimeText)
                        .minimumScaleFactor(0.4)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            } else {
                VStack(alignment: onDark ? .center : .leading, spacing: 4) {
                    if showUpperLabel {
                        Text("TIME LEFT")
                            .font(.system(size: max(9, timerSize * 0.24), weight: .heavy, design: .default))
                            .tracking(1.2)
                            .foregroundStyle(muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    Text(session.plannedEndDate, style: .timer)
                        .font(.system(size: timerSize, weight: .black, design: .default))
                        .foregroundStyle(primary)
                        .monospacedDigit()
                        .minimumScaleFactor(0.45)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: onDark ? .center : .leading)
            }
        } else {
            Text("OPEN APP")
                .font(.system(size: max(14, timerSize * 0.38), weight: .heavy, design: .default))
                .foregroundStyle(primary.opacity(0.45))
                .minimumScaleFactor(0.75)
                .lineLimit(1)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }
}

#Preview(as: .systemSmall) {
    WorkBoundStatusWidget()
} timeline: {
    WorkBoundWidgetEntry(date: .now, state: nil)
}
