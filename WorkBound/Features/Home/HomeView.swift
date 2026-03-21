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
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        countdownSection
                        controls
                        workplaceCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("WorkBound")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(CuteTheme.accentMuted.opacity(0.45), for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(CuteTheme.accentDeep)
                    }
                    .accessibilityLabel("Settings")
                }
            }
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

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(CuteTheme.heartAccent)
                    .font(.title3)
                Text(statusTitle)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(CuteTheme.textSecondary)
            }
            Text(statusDetail)
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .foregroundStyle(CuteTheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusTitle: String {
        if sessionManager.isOvertime() {
            return "Overtime"
        }
        if let inside = locationManager.isInsideWorkplace, inside {
            return "At work"
        }
        return "Not at work"
    }

    private var statusDetail: String {
        if sessionManager.isOvertime() {
            if let ot = sessionManager.overtimeDuration() {
                return "You've been here \(Self.formatHM(ot)) over your goal"
            }
            return "Past your planned end time"
        }
        if sessionManager.state.activeSession != nil {
            return "Session running"
        }
        return "No active session"
    }

    private var countdownSection: some View {
        CuteCard {
            VStack(spacing: 14) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let now = context.date
                    if let session = sessionManager.state.activeSession {
                        if now <= session.plannedEndDate {
                            Text("You have \(Self.formatHM(session.plannedEndDate.timeIntervalSince(now))) left today")
                                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [CuteTheme.accentDeep, CuteTheme.heartAccent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.45)
                        } else {
                            Text("Overtime: \(Self.formatHM(now.timeIntervalSince(session.plannedEndDate)))")
                                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                                .foregroundStyle(CuteTheme.overtime)
                                .multilineTextAlignment(.center)
                        }
                        sessionMeta(session: session, now: now)
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "cup.and.saucer.fill")
                                .font(.system(size: 36))
                                .foregroundStyle(CuteTheme.accent.opacity(0.85))
                            Text("Not started")
                                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                                .foregroundStyle(CuteTheme.textSecondary)
                            Text("Start when you arrive or tap the button below.")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(CuteTheme.textSecondary.opacity(0.9))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func sessionMeta(session: WorkSession, now: Date) -> some View {
        VStack(spacing: 8) {
            HStack {
                Label("Started", systemImage: "sun.min.fill")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(CuteTheme.textSecondary)
                Spacer()
                Text(session.startDate, style: .time)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(CuteTheme.textPrimary)
            }
            HStack {
                Label("Leave by", systemImage: "arrow.right.circle.fill")
                    .font(.system(.caption, design: .rounded).weight(.medium))
                    .foregroundStyle(CuteTheme.textSecondary)
                Spacer()
                Text(session.plannedEndDate, style: .time)
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(CuteTheme.accentDeep)
            }
        }
        .padding(.top, 6)
    }

    private var controls: some View {
        VStack(spacing: 12) {
            if sessionManager.state.activeSession == nil {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    sessionManager.startManualSession()
                } label: {
                    Label("Start workday", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CutePrimaryButtonStyle())
            } else {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    sessionManager.stopSession()
                } label: {
                    Label("Stop session", systemImage: "pause.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CuteSecondaryButtonStyle())
                Button {
                    UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                    sessionManager.resetSession()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .foregroundStyle(CuteTheme.overtime.opacity(0.95))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(CuteSoftButtonStyle())
            }
        }
    }

    private var workplaceCard: some View {
        CuteCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundStyle(CuteTheme.accentDeep)
                    Text("Workplace")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(CuteTheme.textPrimary)
                }
                if let wp = sessionManager.state.workplace {
                    Text(wp.name ?? "Saved location")
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(CuteTheme.textPrimary)
                    Text("Radius \(Int(wp.radius)) m")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(CuteTheme.textSecondary)
                } else {
                    Text("No workplace saved yet.")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(CuteTheme.textSecondary)
                }
                Button {
                    showWorkplaceSetup = true
                } label: {
                    Label(
                        sessionManager.state.workplace == nil ? "Set workplace" : "Edit workplace",
                        systemImage: "heart.text.square.fill"
                    )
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
        if h > 0 {
            return "\(h)h \(m)m"
        }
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
