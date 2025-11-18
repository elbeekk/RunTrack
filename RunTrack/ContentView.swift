internal import CoreLocation
import SwiftUI
import MapKit

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var runManager = RunManager()

    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.3349, longitude: -122.0090),
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    )
    @State private var lastRegionUpdate: Date = .distantPast

    // Use the authoritative route from RunManager (respects pause/resume)
    private var routeCoordinates: [CLLocationCoordinate2D] {
        runManager.route.map { $0.coordinate }
    }

    var body: some View {
        ZStack {
            // Full-screen map
            Map(position: .constant(.region(region))) {
                UserAnnotation()

                if routeCoordinates.count >= 2 {
                    MapPolyline(coordinates: routeCoordinates)
                        .stroke(runManager.isPaused ? .orange : .blue, lineWidth: 4)
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .ignoresSafeArea()

            // Floating bottom panel
            VStack {
                Spacer()
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Run Tracker")
                            .font(.headline)
                        Spacer()
                        // Quick state pill
                        Text(runStateText)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(runManager.isRunning ? (runManager.isPaused ? Color.orange.opacity(0.15) : Color.green.opacity(0.15)) : Color.gray.opacity(0.15))
                            .foregroundStyle(runManager.isRunning ? (runManager.isPaused ? .orange : .green) : .secondary)
                            .clipShape(Capsule())
                    }

                    // Stats row
                    HStack(spacing: 16) {
                        StatItem(title: "Distance", value: String(format: "%.2f km", runManager.distance / 1000))
                        Divider().frame(height: 28)
                        StatItem(title: "Time", value: formatDuration(runManager.duration))
                        Divider().frame(height: 28)
                        StatItem(title: "Pace", value: runManager.pace > 0 ? String(format: "%.2f min/km", runManager.pace) : "--")
                    }

                    // Location status
                    HStack(spacing: 12) {
                        Label("Status: \(statusText)", systemImage: "location.circle")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        if let loc = locationManager.currentLocation {
                            Text(String(format: "%.5f, %.5f", loc.coordinate.latitude, loc.coordinate.longitude))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        } else {
                            Text("No Fix")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Controls row
                    HStack(spacing: 12) {
                        if !runManager.isRunning {
                            Button {
                                runManager.startRun()
                                locationManager.startTracking()
                            } label: {
                                Label("Start Run", systemImage: "play.fill")
                            }
                            .buttonStyle(.borderedProminent)
                        } else {
                            if runManager.isPaused {
                                Button {
                                    runManager.resumeRun()
                                } label: {
                                    Label("Resume", systemImage: "play.circle")
                                }
                                .buttonStyle(.borderedProminent)
                            } else {
                                Button {
                                    runManager.pauseRun()
                                } label: {
                                    Label("Pause", systemImage: "pause.circle")
                                }
                                .buttonStyle(.bordered)
                            }

                            Button(role: .destructive) {
                                runManager.stopRun()
                                locationManager.stopTracking()
                            } label: {
                                Label("Stop", systemImage: "stop.fill")
                            }
                            .buttonStyle(.bordered)
                        }

                        Spacer()

                        // Recenter map button
                        Button {
                            if let coord = locationManager.currentLocation?.coordinate {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    region.center = coord
                                }
                            }
                        } label: {
                            Image(systemName: "location.fill")
                                .padding(8)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 4)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            locationManager.requestPermission()
        }
        .onChange(of: locationManager.currentLocation) { _, newValue in
            // Feed RunManager with new points while running (it already respects pause)
            if let loc = newValue {
                runManager.addLocation(loc)
                updateRegionIfNeeded(to: loc.coordinate)
            }
        }
    }

    private var runStateText: String {
        if !runManager.isRunning { return "Idle" }
        return runManager.isPaused ? "Paused" : "Running"
    }

    private func updateRegionIfNeeded(to coordinate: CLLocationCoordinate2D) {
        let now = Date()
        guard now.timeIntervalSince(lastRegionUpdate) > 1.0 else { return }
        lastRegionUpdate = now
        withAnimation(.easeInOut(duration: 0.25)) {
            region.center = coordinate
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) / 60 % 60
        let seconds = Int(duration) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }

    private var statusText: String {
        switch locationManager.authorizationStatus {
        case .notDetermined: return "Not Asked"
        case .restricted: return "Restricted"
        case .denied: return "Denied"
        case .authorizedAlways: return "Always Allowed"
        case .authorizedWhenInUse: return "When In Use"
        @unknown default: return "Unknown"
        }
    }
}

private struct StatItem: View {
    let title: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .monospacedDigit()
        }
    }
}
