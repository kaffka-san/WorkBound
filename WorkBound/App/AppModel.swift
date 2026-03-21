import Foundation
import SwiftUI
import WorkBoundShared

@MainActor
final class AppModel: ObservableObject {
    let persistence: PersistenceManager
    let notificationManager: NotificationManager
    let liveActivity: LiveActivityManager
    let locationManager: LocationManager
    let sessionManager: WorkSessionManager

    init() {
        let persistence = PersistenceManager()
        let notificationManager = NotificationManager()
        let liveActivity = LiveActivityManager()
        let locationManager = LocationManager()

        self.persistence = persistence
        self.notificationManager = notificationManager
        self.liveActivity = liveActivity
        self.locationManager = locationManager

        let sm = WorkSessionManager(
            persistence: persistence,
            notificationManager: notificationManager,
            onSessionStarted: { session in
                let settings = persistence.loadSettings()
                notificationManager.rescheduleForActiveSession(session, settings: settings)
                notificationManager.scheduleForSessionStartIfNeeded(session, settings: settings)
                Task {
                    await liveActivity.startOrUpdate(
                        for: session,
                        workplaceName: persistence.loadState().workplace?.name
                    )
                }
            },
            onSessionEnded: {
                notificationManager.cancelAllSessionNotifications()
                Task {
                    await liveActivity.endAll()
                }
            }
        )
        self.sessionManager = sm

        locationManager.configure(sessionManager: sm)
        locationManager.applyWorkplace(sessionManager.state.workplace)

        Task {
            await Self.restoreLiveActivity(
                liveActivity: liveActivity,
                session: persistence.loadState().activeSession,
                workplaceName: persistence.loadState().workplace?.name
            )
        }
    }

    private static func restoreLiveActivity(
        liveActivity: LiveActivityManager,
        session: WorkSession?,
        workplaceName: String?
    ) async {
        liveActivity.refreshSupport()
        guard let session else {
            await liveActivity.endAll()
            return
        }
        await liveActivity.startOrUpdate(for: session, workplaceName: workplaceName)
    }

    func restoreLiveActivityIfNeeded() async {
        await Self.restoreLiveActivity(
            liveActivity: liveActivity,
            session: sessionManager.state.activeSession,
            workplaceName: sessionManager.state.workplace?.name
        )
    }

    func onAppear() {
        sessionManager.reloadFromDisk()
        locationManager.applyWorkplace(sessionManager.state.workplace)
        Task {
            await restoreLiveActivityIfNeeded()
        }
    }
}
