import Combine
import CoreLocation
import Foundation
import WorkBoundShared

@MainActor
final class LocationManager: NSObject, ObservableObject {
    @Published private(set) var authorizationStatus: CLAuthorizationStatus
    @Published private(set) var isInsideWorkplace: Bool?
    @Published private(set) var lastError: String?

    private let manager = CLLocationManager()
    private var monitoredRegionIdentifier: String?
    private weak var sessionManager: WorkSessionManager?

    private let regionIdentifier = "workbound.workplace"

    override init() {
        authorizationStatus = manager.authorizationStatus
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func configure(sessionManager: WorkSessionManager) {
        self.sessionManager = sessionManager
    }

    func requestWhenInUse() {
        manager.requestWhenInUseAuthorization()
    }

    func requestAlwaysIfNeeded() {
        if manager.authorizationStatus == .authorizedWhenInUse {
            manager.requestAlwaysAuthorization()
        }
    }

    func applyWorkplace(_ workplace: Workplace?) {
        stopMonitoring()
        guard let workplace else { return }
        let center = CLLocationCoordinate2D(latitude: workplace.latitude, longitude: workplace.longitude)
        let region = CLCircularRegion(
            center: center,
            radius: max(workplace.radius, 50),
            identifier: regionIdentifier
        )
        region.notifyOnEntry = true
        region.notifyOnExit = true
        manager.startMonitoring(for: region)
        monitoredRegionIdentifier = region.identifier
        manager.requestState(for: region)
    }

    func stopMonitoring() {
        for region in manager.monitoredRegions where region.identifier == regionIdentifier {
            manager.stopMonitoring(for: region)
        }
        monitoredRegionIdentifier = nil
        isInsideWorkplace = nil
    }

    private func handleEnter() {
        sessionManager?.startAutomaticSessionIfAllowed()
    }
}

extension LocationManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            authorizationStatus = manager.authorizationStatus
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard region.identifier == regionIdentifier else { return }
        Task { @MainActor in
            isInsideWorkplace = true
            handleEnter()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        guard region.identifier == regionIdentifier else { return }
        Task { @MainActor in
            isInsideWorkplace = false
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didDetermineState state: CLRegionState, for region: CLRegion) {
        guard region.identifier == regionIdentifier else { return }
        Task { @MainActor in
            switch state {
            case .inside:
                isInsideWorkplace = true
            case .outside:
                isInsideWorkplace = false
            case .unknown:
                isInsideWorkplace = nil
            @unknown default:
                isInsideWorkplace = nil
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
        Task { @MainActor in
            lastError = error.localizedDescription
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            lastError = error.localizedDescription
        }
    }
}
