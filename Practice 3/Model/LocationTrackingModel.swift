import Foundation
import CoreLocation

struct SimulationRoute: Identifiable, Hashable {
    let id: String
    let name: String
    let start: CLLocationCoordinate2D
    let end: CLLocationCoordinate2D
    let steps: Int

    static func == (lhs: SimulationRoute, rhs: SimulationRoute) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct LocationTrackingModel {
    var currentLocation: CLLocation?
    var previousLocation: CLLocation?
    var lastUpdateTime: Date?
    var isTracking: Bool = false
    var isSimulating: Bool = false

    var desiredAccuracy: CLLocationAccuracy = kCLLocationAccuracyBest
    var distanceFilter: CLLocationDistance = 10 // meters
    var minDistanceThreshold: CLLocationDistance = 5 // meters

    var totalDistance: CLLocationDistance = 0
    var lastDistance: CLLocationDistance = 0
    var trackedCoordinates: [CLLocationCoordinate2D] = []
}
