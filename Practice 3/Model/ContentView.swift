import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        NavigationStack {
            ZStack {
                FoxTheme.bg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Top Header
                        HStack {
                            FoxBadge(
                                isTracking: locationManager.isTracking,
                                isSimulating: locationManager.isSimulating
                            )

                            Spacer()

                            Button {
                                locationManager.requestPermission()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "location.circle")
                                        .font(.caption.weight(.bold))
                                    Text("Permission")
                                        .font(.system(.caption, design: .rounded).weight(.bold))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .foregroundStyle(FoxTheme.orangePrimary)
                                .background(FoxTheme.cardBg, in: Capsule())
                                .overlay(Capsule().stroke(FoxTheme.border, lineWidth: 1.5))
                            }
                        }

                        // Route presets
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(locationManager.availableRoutes) { route in
                                    let isSelected = route.id == locationManager.selectedRouteId
                                    Button {
                                        locationManager.selectRoute(id: route.id)
                                    } label: {
                                        Text(route.name)
                                            .font(.system(.caption, design: .rounded).weight(.bold))
                                            .foregroundStyle(isSelected ? .white : FoxTheme.textDark)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                Capsule().fill(isSelected ? FoxTheme.orangePrimary : FoxTheme.cardBg)
                                            )
                                            .overlay(
                                                Capsule().stroke(FoxTheme.border, lineWidth: 1.2)
                                            )
                                    }
                                }
                            }
                        }

                        // Simulate A -> B button
                        Button {
                            locationManager.startRouteSimulation()
                        } label: {
                            Label(
                                locationManager.isSimulating ? "Simulating A → B..." : "Simulate A → B",
                                systemImage: "point.topleft.down.curvedto.point.bottomright.up"
                            )
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                            .foregroundStyle(FoxTheme.textDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(FoxTheme.lightOrange, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(FoxTheme.border, lineWidth: 1.5)
                            )
                        }

                        // Map card
                        FoxMapCard(
                            routeTitle: locationManager.selectedRoute.name,
                            pointA: locationManager.pointA,
                            pointB: locationManager.pointB,
                            currentLocation: locationManager.currentLocation,
                            routeCoordinates: locationManager.trackedCoordinates
                        )

                        // Telemetry Card
                        FoxCard {
                            VStack(spacing: 12) {
                                HStack {
                                    Text("CURRENT TELEMETRY")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .foregroundStyle(FoxTheme.orangePrimary)
                                    Spacer()
                                    Text("★ Smart Location ★")
                                        .font(.system(.caption2, design: .rounded).weight(.bold))
                                        .foregroundStyle(FoxTheme.border)
                                }

                                Divider().overlay(FoxTheme.border.opacity(0.4))

                                HStack(alignment: .center, spacing: 14) {
                                    VStack(spacing: 4) {
                                        ZStack {
                                            Circle()
                                                .fill(FoxTheme.lightOrange)
                                                .frame(width: 72, height: 72)

                                            Image(systemName: "sparkles")
                                                .font(.system(size: 30, weight: .semibold))
                                                .foregroundStyle(FoxTheme.orangePrimary)
                                        }
                                        Text("Watching")
                                            .font(.system(.caption2, design: .rounded).weight(.bold))
                                            .foregroundStyle(FoxTheme.textDark)
                                    }

                                    VStack(alignment: .leading, spacing: 10) {
                                        HStack(spacing: 20) {
                                            FoxTelemetryRow(
                                                title: "Latitude",
                                                value: formattedCoordinate(locationManager.currentLocation?.coordinate.latitude)
                                            )
                                            FoxTelemetryRow(
                                                title: "Longitude",
                                                value: formattedCoordinate(locationManager.currentLocation?.coordinate.longitude)
                                            )
                                        }

                                        HStack(spacing: 20) {
                                            FoxTelemetryRow(
                                                title: "Accuracy",
                                                value: formattedAccuracy(locationManager.currentLocation?.horizontalAccuracy)
                                            )
                                            FoxTelemetryRow(
                                                title: "Last Update",
                                                value: locationManager.lastUpdateTime?.formatted(date: .omitted, time: .standard) ?? "-"
                                            )
                                        }
                                    }
                                    Spacer()
                                }
                            }
                        }

                        // Stats Cards Row
                        HStack(spacing: 14) {
                            FoxCard {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Image(systemName: "heart.fill")
                                            .foregroundStyle(FoxTheme.orangePrimary)
                                        Text("Total Distance")
                                            .font(.system(.caption, design: .rounded).weight(.bold))
                                            .foregroundStyle(FoxTheme.textDark.opacity(0.8))
                                        Spacer()
                                        Text("🐾")
                                    }

                                    Text(String(format: "%.1f m", locationManager.totalDistance))
                                        .font(.system(.title2, design: .rounded).weight(.bold))
                                        .foregroundStyle(FoxTheme.orangePrimary)

                                    Text("Keep going! ♥")
                                        .font(.system(.caption2, design: .rounded).weight(.medium))
                                        .foregroundStyle(FoxTheme.textDark.opacity(0.6))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            FoxCard {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Image(systemName: "figure.walk")
                                            .foregroundStyle(FoxTheme.orangePrimary)
                                        Text("Last Movement")
                                            .font(.system(.caption, design: .rounded).weight(.bold))
                                            .foregroundStyle(FoxTheme.textDark.opacity(0.8))
                                        Spacer()
                                        Text("★")
                                            .foregroundStyle(FoxTheme.border)
                                    }

                                    Text(String(format: "%.1f m", locationManager.lastDistance))
                                        .font(.system(.title2, design: .rounded).weight(.bold))
                                        .foregroundStyle(FoxTheme.orangePrimary)

                                    Text("Moving forward ★")
                                        .font(.system(.caption2, design: .rounded).weight(.medium))
                                        .foregroundStyle(FoxTheme.textDark.opacity(0.6))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        // Control Buttons
                        HStack(spacing: 12) {
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                    locationManager.resetDistance()
                                }
                            } label: {
                                Label("Reset", systemImage: "arrow.counterclockwise")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    .foregroundStyle(FoxTheme.orangePrimary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(FoxTheme.cardBg, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(FoxTheme.border, lineWidth: 2)
                                    )
                            }

                            if locationManager.isTracking {
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                        locationManager.stopTracking()
                                    }
                                } label: {
                                    Label("Stop Tracking", systemImage: "stop.fill")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(FoxTheme.orangePrimary, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                }
                            } else {
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                        locationManager.startTracking()
                                    }
                                } label: {
                                    Label("Start Tracking", systemImage: "play.fill")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .foregroundStyle(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(FoxTheme.border, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                }
                            }
                        }

                        // Bottom Quote
                        VStack(spacing: 4) {
                            Text("🦊 Every step we take brings us closer.")
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .foregroundStyle(FoxTheme.textDark)
                            Text("A journey of becoming ★")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(FoxTheme.textDark.opacity(0.6))
                        }
                        .padding(.top, 8)
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Smart Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
        }
    }

    private func formattedCoordinate(_ value: Double?) -> String {
        guard let value else { return "-" }
        return String(format: "%.4f°", value)
    }

    private func formattedAccuracy(_ value: Double?) -> String {
        guard let value, value >= 0 else { return "-" }
        return String(format: "±%.0f m", value)
    }
}
