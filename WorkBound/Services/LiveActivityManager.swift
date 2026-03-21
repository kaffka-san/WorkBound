import ActivityKit
import Combine
import Foundation
import WorkBoundShared

@MainActor
final class LiveActivityManager: ObservableObject {
    @Published private(set) var isSupported: Bool

    init() {
        isSupported = ActivityAuthorizationInfo().areActivitiesEnabled
    }

    func refreshSupport() {
        isSupported = ActivityAuthorizationInfo().areActivitiesEnabled
    }

    func startOrUpdate(for session: WorkSession, workplaceName: String?) async {
        guard isSupported else { return }
        let attrs = WorkTimerAttributes(workplaceName: workplaceName)
        let overtime = Date() > session.plannedEndDate
        let state = WorkTimerAttributes.ContentState(
            startDate: session.startDate,
            endDate: session.plannedEndDate,
            isOvertime: overtime
        )
        let content = ActivityContent(state: state, staleDate: nil)
        if let existing = Activity<WorkTimerAttributes>.activities.first {
            await existing.update(content)
            return
        }
        do {
            _ = try Activity.request(attributes: attrs, content: content)
        } catch {
            // Live Activity unavailable (simulator, disabled, etc.)
        }
    }

    func update(for session: WorkSession) async {
        guard isSupported else { return }
        let overtime = Date() > session.plannedEndDate
        let state = WorkTimerAttributes.ContentState(
            startDate: session.startDate,
            endDate: session.plannedEndDate,
            isOvertime: overtime
        )
        let content = ActivityContent(state: state, staleDate: nil)
        for activity in Activity<WorkTimerAttributes>.activities {
            await activity.update(content)
        }
    }

    func endAll() async {
        for activity in Activity<WorkTimerAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
