//
//  DirectionServices.swift
//  Bike-E-Buddy
//
//  Created by Jayden Williams on 7/21/26.
//

import Foundation

let mapboxAccessToken = "pk.eyJ1IjoiYmlrZWVidWRkaWVzIiwiYSI6ImNtcnY3NHA0dDA1OWsyem9oYjNrdHY0cXkifQ.q8aYHclNINomiJaVhPpqOg"

func buildDirectionsURL(originLat: Double, originLng: Double,
                         destLat: Double, destLng: Double) -> URL? {
    let coordinates = "\(originLng),\(originLat);\(destLng),\(destLat)"
    let urlString = "https://api.mapbox.com/directions/v5/mapbox/cycling/\(coordinates)"
        + "?alternatives=false"
        + "&geometries=geojson"
        + "&steps=true"
        + "&access_token=\(mapboxAccessToken)"
    return URL(string: urlString)
}
struct DirectionsResponse: Codable {
    let routes: [Route]
}

struct Route: Codable {
    let legs: [Leg]
    let distance: Double   // total route distance, meters
    let duration: Double   // total estimated time, seconds
}

struct Leg: Codable {
    let steps: [Step]
}



struct Step: Codable {
    let distance: Double
    let duration: Double
    let name: String            // street name, e.g. "Main St"
    let maneuver: Maneuver
}

struct Maneuver: Codable {
    let location: [Double]
    let type: String
    let modifier: String?
    let instruction: String     // human-readable, e.g. "Turn left onto Main St"
}

func fetchDirections(originLat: Double, originLng: Double,
                      destLat: Double, destLng: Double,
                      completion: @escaping (Result<DirectionsResponse, Error>) -> Void) {
    guard let url = buildDirectionsURL(originLat: originLat, originLng: originLng,
                                        destLat: destLat, destLng: destLng) else {
        return
    }

    URLSession.shared.dataTask(with: url) { data, response, error in
        if let error = error {
            completion(.failure(error))
            return
        }
        guard let data = data else { return }

        do {
            let decoded = try JSONDecoder().decode(DirectionsResponse.self, from: data)
            completion(.success(decoded))
        } catch {
            completion(.failure(error))
        }
    }.resume()
}
