import Foundation
import CoreLocation
import Combine
import MapKit

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var simulationTimer: Timer?
    private var simulationIndex: Int = 0
    private var simulatedRoute: [CLLocation] = []

    let availableRoutes: [SimulationRoute] = [
        SimulationRoute(
            id: "vnu",
            name: "VNU Campus Walk",
            start: CLLocationCoordinate2D(latitude: 10.8778, longitude: 106.8016),
            end: CLLocationCoordinate2D(latitude: 10.8686, longitude: 106.7958),
            steps: 12
        ),
        SimulationRoute(
            id: "thuduc",
            name: "Thu Duc Loop",
            start: CLLocationCoordinate2D(latitude: 10.8505, longitude: 106.7717),
            end: CLLocationCoordinate2D(latitude: 10.8702, longitude: 106.7824),
            steps: 14
        ),
        SimulationRoute(
            id: "downtown",
            name: "Downtown Stroll",
            start: CLLocationCoordinate2D(latitude: 10.7769, longitude: 106.7009),
            end: CLLocationCoordinate2D(latitude: 10.7831, longitude: 106.7048),
            steps: 10
        )
    ]

    @Published var selectedRouteId: String = "vnu"
    @Published private(set) var model = LocationTrackingModel()
    @Published var authorizationStatus: CLAuthorizationStatus

    var selectedRoute: SimulationRoute {
        availableRoutes.first { $0.id == selectedRouteId } ?? availableRoutes[0]
    }

    var pointA: CLLocationCoordinate2D { selectedRoute.start }
    var pointB: CLLocationCoordinate2D { selectedRoute.end }

    var currentLocation: CLLocation? { model.currentLocation }
    var isTracking: Bool { model.isTracking }
    var isSimulating: Bool { model.isSimulating }
    var totalDistance: CLLocationDistance { model.totalDistance }
    var lastDistance: CLLocationDistance { model.lastDistance }
    var lastUpdateTime: Date? { model.lastUpdateTime }
    var trackedCoordinates: [CLLocationCoordinate2D] { model.trackedCoordinates }

    override init() {
        self.authorizationStatus = manager.authorizationStatus
        super.init()

        manager.delegate = self
        manager.desiredAccuracy = model.desiredAccuracy
        manager.distanceFilter = model.distanceFilter
        manager.allowsBackgroundLocationUpdates = false
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func selectRoute(id: String) {
        selectedRouteId = id
        stopSimulation()
        resetDistance()
    }

    func startTracking() {
        stopSimulation()
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            requestPermission()
            return
        }
        manager.startUpdatingLocation()
        model.isTracking = true
    }

    func stopTracking() {
        manager.stopUpdatingLocation()
        stopSimulation()
        model.isTracking = false
    }

    func startRouteSimulation() {
        manager.stopUpdatingLocation()
        stopSimulation()

        resetDistance()
        let route = selectedRoute
        model.isSimulating = true
        model.isTracking = true

        Self.buildRoadRoute(from: route.start, to: route.end) { [weak self] points in
            guard let self, self.model.isSimulating else { return }
            self.simulatedRoute = points
            self.simulationIndex = 0

            if let first = self.simulatedRoute.first {
                self.ingestLocation(first)
                self.simulationIndex = 1
            }

            self.simulationTimer = Timer.scheduledTimer(withTimeInterval: 0.7, repeats: true) { [weak self] _ in
                guard let self else { return }
                guard self.simulationIndex < self.simulatedRoute.count else {
                    self.stopSimulation()
                    self.model.isTracking = false
                    return
                }
                self.ingestLocation(self.simulatedRoute[self.simulationIndex])
                self.simulationIndex += 1
            }
        }
    }

    func stopSimulation() {
        simulationTimer?.invalidate()
        simulationTimer = nil
        model.isSimulating = false
    }

    func resetDistance() {
        model.totalDistance = 0
        model.lastDistance = 0
        model.previousLocation = nil
        model.trackedCoordinates = []
    }

    private func isValidLocation(_ location: CLLocation) -> Bool {
        guard location.horizontalAccuracy >= 0 else { return false }
        guard location.horizontalAccuracy <= 100 else { return false }
        return true
    }

    private func ingestLocation(_ newLocation: CLLocation) {
        guard isValidLocation(newLocation) else { return }

        if let previous = model.previousLocation {
            let distance = previous.distance(from: newLocation)
            if distance >= model.minDistanceThreshold {
                model.lastDistance = distance
                model.totalDistance += distance
                model.previousLocation = newLocation
            }
        } else {
            model.previousLocation = newLocation
        }

        model.currentLocation = newLocation
        model.lastUpdateTime = newLocation.timestamp
        model.trackedCoordinates.append(newLocation.coordinate)
    }

    private static func buildRoadRoute(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D,
        completion: @escaping ([CLLocation]) -> Void
    ) {
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: end))
        request.transportType = .walking

        MKDirections(request: request).calculate { response, _ in
            let locations: [CLLocation]
            if let route = response?.routes.first {
                let coords = route.polyline.coordinates.filter { CLLocationCoordinate2DIsValid($0) }
                let now = Date()
                locations = coords.enumerated().map { idx, coord in
                    CLLocation(
                        coordinate: coord,
                        altitude: 0,
                        horizontalAccuracy: 8,
                        verticalAccuracy: 10,
                        timestamp: now.addingTimeInterval(Double(idx))
                    )
                }
            } else {
                locations = []
            }

            DispatchQueue.main.async {
                completion(locations.isEmpty ? makeLinearRoute(from: start, to: end, steps: 12) : locations)
            }
        }
    }

    private static func makeLinearRoute(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D,
        steps: Int
    ) -> [CLLocation] {
        guard steps > 1 else {
            return [CLLocation(latitude: start.latitude, longitude: start.longitude)]
        }
        return (0...steps).map { i in
            let t = Double(i) / Double(steps)
            let lat = start.latitude + (end.latitude - start.latitude) * t
            let lon = start.longitude + (end.longitude - start.longitude) * t
            return CLLocation(
                coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon),
                altitude: 0,
                horizontalAccuracy: 8,
                verticalAccuracy: 10,
                timestamp: Date().addingTimeInterval(Double(i))
            )
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard !model.isSimulating, let newLocation = locations.last else { return }
        ingestLocation(newLocation)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}

private extension MKPolyline {
    var coordinates: [CLLocationCoordinate2D] {
        var coords = Array(repeating: kCLLocationCoordinate2DInvalid, count: pointCount)
        getCoordinates(&coords, range: NSRange(location: 0, length: pointCount))
        return coords
    }
}
