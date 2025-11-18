//
//  LocationManager.swift
//  RunTrack
//
//  Created by Elbek Mirzamakhmudov on 12/11/25.
//
import Combine
internal import CoreLocation


class LocationManager: NSObject, ObservableObject,CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()

    
    @Published var locations: [CLLocation] = []
     @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
     @Published var currentLocation: CLLocation?
    
    
    override init(){
        super.init()
        locationManager.delegate = self
           locationManager.desiredAccuracy = kCLLocationAccuracyBest
           locationManager.distanceFilter = 10
           locationManager.allowsBackgroundLocationUpdates = true
           locationManager.pausesLocationUpdatesAutomatically = false
    }
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    func startTracking() {
        locationManager.startUpdatingLocation()
    }

    func stopTracking() {
        locationManager.stopUpdatingLocation()
    }
    
    // Your code goes here
}

extension LocationManager {
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.currentLocation = location
        self.locations.append(location)
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }
}
