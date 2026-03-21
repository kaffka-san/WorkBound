import SwiftUI
import UIKit
import WorkBoundShared

struct HomeView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var sessionManager: WorkSessionManager
    @EnvironmentObject private var locationManager: LocationManager
    @EnvironmentObject private var liveActivity: LiveActivityManager

    @State private var showWorkplaceSetup = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                CuteScreenBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        welcomeBanner
                        statusLine
                        timerHero
                        controls
                        weekProgressDecoration
                        workplaceCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("WORKBOUND")
                        .font(.system(.headline, design: .default).weight(.heavy))
                        .tracking(2)
                        .foregroundStyle(CuteTheme.textPrimary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(CuteTheme.textPrimary)
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .toolbarBackground(CuteTheme.backgroundTop.opacity(0.95), for: .navigationBar)
            .sheet(isPresented: $showWorkplaceSetup) {
                WorkplaceSetupView()
                    .environmentObject(appModel)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(appModel)
            }
            .onAppear {
                locationManager.requestWhenInUse()
                appModel.onAppear()
            }
            .onReceive(Timer.publish(every: 30, on: .main, in: .common).autoconnect()) { _ in
                guard sessionManager.state.activeSession != nil else { return }
                Task {
                    if let s = sessionManager.state.activeSession {
                        await liveActivity.update(for: s)
                    }
                }
            }
        }
        .tint(CuteTheme.accentDeep)
    }

    private var welcomeBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("WELCOME BACK!")
                .font(.system(.title2, design: .default).weight(.heavy))
                .foregroundStyle(Color.white)
                .tracking(1)
            Text("Your workday timer")
                .font(.system(.subheadline, design: .default).weight(.medium))
                .foregroundStyle(Color.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(CuteTheme.accentDeep)
        }
    }

    private var statusLine: some View {
        HStack {
            Text(statusTitle.uppercased())
                .font(.system(.caption, design: .default).weight(.heavy))
                .tracking(1.2)
                .foregroundStyle(CuteTheme.textSecondary)
            Spacer()
            Text(statusDetail)
                .font(.system(.caption, design: .default).weight(.semibold))
                .foregroundStyle(CuteTheme.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }

    private var statusTitle: String {
        if sessionManager.isOvertime() { return "Overtime" }
        if let inside = locationManager.isInsideWorkplace, inside { return "At work" }
        return "Away"
    }

    private var statusDetail: String {
        if sessionManager.isOvertime() {
            if let ot = sessionManager.overtimeDuration() {
                return "\(Self.formatHM(ot)) over goal"
            }
            return "Past planned end"
        }
        if sessionManager.state.activeSession != nil { return "Session running" }
        return "No active session"
    }

    private var timerHero: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let now = context.date
            GeometryReader { geo in
                let side = min(geo.size.width, 320)
                ZStack {
                    Circle()
                        .fill(CuteTheme.accentDeep)
                        .frame(width: side, height: side)
                        .shadow(color: Color.black.opacity(0.2), radius: 20, y: 12)

                    if let session = sessionManager.state.activeSession {
                        workdayProgressRing(side: side, session: session, now: now)

                        VStack(spacing: 10) {
                            Text(sessionManager.isOvertime(at: now) ? "OVERTIME" : "WORKDAY")
                                .font(.system(.caption, design: .default).weight(.heavy))
                                .tracking(2)
                                .foregroundStyle(Color.white.opacity(0.55))

                            if now <= session.plannedEndDate {
                                Text(session.plannedEndDate, style: .timer)
                                    .font(.system(size: side * 0.14, weight: .heavy, design: .default))
                                    .foregroundStyle(Color.white)
                                    .monospacedDigit()
                                    .minimumScaleFactor(0.5)
                                    .lineLimit(1)
                            } else {
                                Text(Self.formatHM(now.timeIntervalSince(session.plannedEndDate)))
                                    .font(.system(size: side * 0.13, weight: .heavy, design: .default))
                                    .foregroundStyle(CuteTheme.overtime)
                                    .minimumScaleFactor(0.5)
                            }

                            Text("Leave \(session.plannedEndDate, style: .time)")
                                .font(.system(.footnote, design: .default).weight(.semibold))
                                .foregroundStyle(Color.white.opacity(0.75))
                        }
                        .padding(side * 0.12)
                    } else {
                        VStack(spacing: 12) {
                            Text("READY")
                                .font(.system(.caption, design: .default).weight(.heavy))
                                .tracking(3)
                                .foregroundStyle(Color.white.opacity(0.5))
                            Text("— : —")
                                .font(.system(size: side * 0.11, weight: .heavy, design: .default))
                                .foregroundStyle(Color.white.opacity(0.35))
                        }
                    }
                }
                .frame(width: geo.size.width, height: side + 8)
            }
            .frame(height: 328)
        }
    }

    private func workdayProgressRing(side: CGFloat, session: WorkSession, now: Date) -> some View {
        let total = session.plannedEndDate.timeIntervalSince(session.startDate)
        let elapsed = now.timeIntervalSince(session.startDate)
        let raw = total > 0 ? elapsed / total : 0
        let p = min(max(raw, 0), 1)

        return Circle()
            .trim(from: 0, to: p)
            .stroke(
                AngularGradient(
                    colors: [CuteTheme.heartAccent, CuteTheme.accent, CuteTheme.heartAccent],
                    center: .center
                ),
                style: StrokeStyle(lineWidth: 6, lineCap: .round)
            )
            .frame(width: side + 14, height: side + 14)
            .rotationEffect(.degrees(-90))
    }

    private var weekProgressDecoration: some View {
        let heights: [CGFloat] = [0.35, 0.55, 0.4, 0.9, 0.5, 0.65, 0.45]
        return VStack(alignment: .leading, spacing: 12) {
            Text("THIS WEEK")
                .font(.system(.caption, design: .default).weight(.heavy))
                .tracking(1.5)
                .foregroundStyle(Color.white.opacity(0.9))
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(0..<7, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(i % 2 == 0 ? WorkBoundAppearance.purpleBarLight : WorkBoundAppearance.purpleBarDark)
                        .frame(width: 18, height: 52 * heights[i])
                        .overlay {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(CuteTheme.accentDeep)
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            if sessionManager.state.activeSession == nil {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    sessionManager.startManualSession()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                        Text("Start workday")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(CutePrimaryButtonStyle())
            } else {
                HStack(spacing: 12) {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        sessionManager.stopSession()
                    } label: {
                        Label("Stop", systemImage: "stop.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(CutePrimaryButtonStyle())

                    Button {
                        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                        sessionManager.resetSession()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.title3.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                    }
                    .buttonStyle(CuteSecondaryButtonStyle())
                }
            }
        }
    }

    private var workplaceCard: some View {
        CuteCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("WORKPLACE")
                    .font(.system(.caption, design: .default).weight(.heavy))
                    .tracking(1.5)
                    .foregroundStyle(CuteTheme.textSecondary)
                if let wp = sessionManager.state.workplace {
                    Text(wp.name ?? "Saved location")
                        .font(.system(.title3, design: .default).weight(.heavy))
                        .foregroundStyle(CuteTheme.textPrimary)
                    Text("Radius \(Int(wp.radius)) m")
                        .font(.system(.subheadline, design: .default).weight(.medium))
                        .foregroundStyle(CuteTheme.textSecondary)
                } else {
                    Text("None saved")
                        .font(.system(.body, design: .default).weight(.semibold))
                        .foregroundStyle(CuteTheme.textSecondary)
                }
                Button {
                    showWorkplaceSetup = true
                } label: {
                    Text(sessionManager.state.workplace == nil ? "SET LOCATION" : "EDIT LOCATION")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CuteSecondaryButtonStyle())
            }
        }
    }

    private static func formatHM(_ interval: TimeInterval) -> String {
        let sec = Int(max(0, interval))
        let h = sec / 3600
        let m = (sec % 3600) / 60
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m"
    }
}

#Preview {
    HomeView()
        .environmentObject(AppModel())
        .environmentObject(WorkSessionManager(
            persistence: PersistenceManager(),
            notificationManager: NotificationManager(),
            onSessionStarted: { _ in },
            onSessionEnded: {}
        ))
        .environmentObject(LocationManager())
        .environmentObject(LiveActivityManager())
        .environmentObject(NotificationManager())
}
