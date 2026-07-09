import CoreLocation
import SwiftUI
import Combine

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var currentLocation: CLLocation?
    @Published var authorizationStatus: CLAuthorizationStatus?
    @Published var errorMessage: String?
    @Published var isAuthorized = false
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        checkAuthorization()
    }
    
    private func checkAuthorization() {
        authorizationStatus = manager.authorizationStatus
        handleAuthorizationStatus(manager.authorizationStatus)
    }
    
    private func handleAuthorizationStatus(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined:
            errorMessage = "Location permission not determined"
            isAuthorized = false
        case .restricted:
            errorMessage = "Location access restricted"
            isAuthorized = false
        case .denied:
            errorMessage = "Location permission denied. Please enable in Settings."
            isAuthorized = false
        case .authorizedWhenInUse, .authorizedAlways:
            errorMessage = nil
            isAuthorized = true
            startUpdating()
        @unknown default:
            errorMessage = "Unknown authorization status"
            isAuthorized = false
        }
    }
    
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }
    
    func startUpdating() {
        guard isAuthorized else {
            errorMessage = "Location permission not granted"
            return
        }
        manager.startUpdatingLocation()
    }
    
    func stopUpdating() {
        manager.stopUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.last
        errorMessage = nil
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                errorMessage = "Location access denied"
                isAuthorized = false
            case .network:
                errorMessage = "Network error getting location"
            default:
                errorMessage = error.localizedDescription
            }
        } else {
            errorMessage = error.localizedDescription
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        handleAuthorizationStatus(manager.authorizationStatus)
    }
}
