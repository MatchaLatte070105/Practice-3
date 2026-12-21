import SwiftUI
import MapKit

struct FoxMapCard: View {
    let routeTitle: String
    let pointA: CLLocationCoordinate2D
    let pointB: CLLocationCoordinate2D
    let currentLocation: CLLocation?
    let routeCoordinates: [CLLocationCoordinate2D]

    @State private var cameraPosition: MapCameraPosition

    init(
        routeTitle: String,
        pointA: CLLocationCoordinate2D,
        pointB: CLLocationCoordinate2D,
        currentLocation: CLLocation?,
        routeCoordinates: [CLLocationCoordinate2D]
    ) {
        self.routeTitle = routeTitle
        self.pointA = pointA
        self.pointB = pointB
        self.currentLocation = currentLocation
        self.routeCoordinates = routeCoordinates

        _cameraPosition = State(initialValue: Self.regionBetween(pointA, and: pointB))
    }

    var body: some View {
        FoxCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("ROUTE MAP")
                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                        .foregroundStyle(FoxTheme.orangePrimary)
                    Spacer()
                    Text(routeTitle)
                        .font(.system(.caption2, design: .rounded).weight(.bold))
                        .foregroundStyle(FoxTheme.textDark.opacity(0.7))
                }

                Map(position: $cameraPosition) {
                    Marker("Point A", coordinate: pointA)
                        .tint(.orange)

                    Marker("Point B", coordinate: pointB)
                        .tint(.brown)

                    if let coord = currentLocation?.coordinate {
                        Annotation("Current", coordinate: coord) {
                            Image(systemName: "location.north.fill")
                                .font(.callout.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(8)
                                .background(FoxTheme.orangePrimary, in: Circle())
                                .overlay(Circle().stroke(FoxTheme.cardBg, lineWidth: 2))
                        }
                    }

                    if routeCoordinates.count >= 2 {
                        MapPolyline(coordinates: routeCoordinates)
                            .stroke(FoxTheme.orangePrimary, lineWidth: 4)
                    }
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(FoxTheme.border.opacity(0.7), lineWidth: 1.5)
                )
            }
        }
        .onChange(of: pointA.latitude) { _, _ in
            withAnimation(.easeInOut(duration: 0.45)) {
                cameraPosition = Self.regionBetween(pointA, and: pointB)
            }
        }
        .onChange(of: currentLocation?.coordinate.latitude) { _, _ in
            guard let coord = currentLocation?.coordinate else { return }
            withAnimation(.easeInOut(duration: 0.4)) {
                cameraPosition = .region(
                    MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
                    )
                )
            }
        }
    }

    private static func regionBetween(
        _ a: CLLocationCoordinate2D,
        and b: CLLocationCoordinate2D
    ) -> MapCameraPosition {
        let centerLat = (a.latitude + b.latitude) / 2
        let centerLon = (a.longitude + b.longitude) / 2
        let latDelta = max(abs(a.latitude - b.latitude) * 1.8, 0.015)
        let lonDelta = max(abs(a.longitude - b.longitude) * 1.8, 0.015)
        return .region(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
                span: MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
            )
        )
    }
}
