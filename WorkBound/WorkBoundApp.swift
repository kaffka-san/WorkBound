import SwiftUI

@main
struct WorkBoundApp: App {
    @StateObject private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(appModel)
                .environmentObject(appModel.sessionManager)
                .environmentObject(appModel.locationManager)
                .environmentObject(appModel.liveActivity)
                .environmentObject(appModel.notificationManager)
        }
    }
}
