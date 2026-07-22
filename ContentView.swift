import SwiftUI
import CoreLocation
import SwiftUI
import Turf
import MapboxCommonWrapper

import CoreLocation



struct ContentView: View {
    @StateObject private var locationManager = LocationManager()

    var body: some View {
        Text("Lagom.")
            .onAppear {
                locationManager.requestPermission()
            }
            .onChange(of: locationManager.currentLocation) { _, newLocation in
                guard let location = newLocation else { return }
                print(location.coordinate.latitude)
                print(location.coordinate.longitude)
                fetchDirections(originLat: location.coordinate.latitude,
                                 originLng: location.coordinate.longitude,
                                 destLat: 39.1901, destLng: -77.2600)
                    { result in
                    switch result {
                    case .success(let directions):
                        guard let firstLeg = directions.routes.first?.legs.first else { return }
                        for step in firstLeg.steps {
                            print("Step: \(step.maneuver.instruction)")
                        }
                    case .failure(let error):
                        print("Error: \(error)")
                    }
                }
            }
    }
}

