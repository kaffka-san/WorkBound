import CoreLocation
import MapKit
import SwiftUI
import WorkBoundShared

struct WorkplaceSetupView: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var radius: Double = 100
    @State private var position: MapCameraPosition = .automatic
    @State private var pin: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 37.3349, longitude: -122.0090)
    @State private var searchText = ""
    @State private var searchMessage: String?

    private let radiusRange: ClosedRange<Double> = 50...300

    var body: some View {
        NavigationStack {
            ZStack {
                CuteScreenBackground()
                VStack(spacing: 0) {
                    mapSection
                    formSection
                }
            }
            .navigationTitle("Workplace")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CuteTheme.accentMuted.opacity(0.5), for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(CuteTheme.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .font(.system(.body, design: .rounded).weight(.semibold))
                        .foregroundStyle(CuteTheme.accentDeep)
                }
            }
            .onAppear {
                if let wp = appModel.sessionManager.state.workplace {
                    pin = CLLocationCoordinate2D(latitude: wp.latitude, longitude: wp.longitude)
                    radius = wp.radius
                    name = wp.name ?? ""
                    position = .region(MKCoordinateRegion(center: pin, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
                } else {
                    position = .region(MKCoordinateRegion(center: pin, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)))
                }
            }
        }
        .tint(CuteTheme.accentDeep)
    }

    private var mapSection: some View {
        ZStack(alignment: .bottom) {
            Map(position: $position) {
                Annotation("Workplace", coordinate: pin) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.title)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, CuteTheme.accentDeep, CuteTheme.accent)
                        .shadow(color: CuteTheme.accentDeep.opacity(0.4), radius: 4, y: 2)
                }
            }
            .mapStyle(.standard)
            .onMapCameraChange { context in
                pin = context.region.center
            }

            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    TextField("Search address or place", text: $searchText)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(CuteTheme.cardBackground)
                                .shadow(color: CuteTheme.accent.opacity(0.2), radius: 6, y: 2)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(CuteTheme.accent.opacity(0.35), lineWidth: 1)
                        }
                        .submitLabel(.search)
                        .onSubmit { runSearch() }
                    Button("Search", action: runSearch)
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [CuteTheme.accent, CuteTheme.accentDeep],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        }
                }
                .padding(.horizontal)
                if let searchMessage {
                    Text(searchMessage)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(CuteTheme.textSecondary)
                }
            }
            .padding(.bottom, 10)
        }
        .frame(height: 320)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var formSection: some View {
        Form {
            Section("Details") {
                TextField("Name (optional)", text: $name)
                    .font(.system(.body, design: .rounded))
                VStack(alignment: .leading, spacing: 8) {
                    Text("Geofence radius: \(Int(radius)) m")
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(CuteTheme.textPrimary)
                    Slider(value: $radius, in: radiusRange, step: 10)
                        .tint(CuteTheme.accentDeep)
                }
            }
            Section {
                Text("Drag the map to place the pin at your workplace. The geofence is centered on the pin.")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(CuteTheme.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .tint(CuteTheme.accentDeep)
    }

    private func runSearch() {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        searchMessage = nil
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = q
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let error {
                searchMessage = error.localizedDescription
                return
            }
            guard let item = response?.mapItems.first else {
                searchMessage = "No results"
                return
            }
            let c = item.placemark.coordinate
            pin = c
            position = .region(MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
            if name.isEmpty, let title = item.name {
                name = title
            }
        }
    }

    private func save() {
        let wp = Workplace(
            latitude: pin.latitude,
            longitude: pin.longitude,
            radius: radius,
            name: name.isEmpty ? nil : name
        )
        appModel.sessionManager.setWorkplace(wp)
        appModel.locationManager.applyWorkplace(wp)
        appModel.locationManager.requestAlwaysIfNeeded()
        dismiss()
    }
}
