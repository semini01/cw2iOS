//
//  LocationManager.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-18.
//

import Foundation
import CoreLocation
import MapKit

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var userLocation: CLLocationCoordinate2D?
    
    @Published var permissionDenied: Bool = false


    override init() {
            super.init()
            manager.delegate = self
            manager.desiredAccuracy = kCLLocationAccuracyBest
            manager.requestWhenInUseAuthorization()   // ask permission
            manager.startUpdatingLocation()           // start GPS updates
        }

    func requestLocationAccess() {
            let status = manager.authorizationStatus
            
            switch status {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .authorizedWhenInUse, .authorizedAlways:
                manager.startUpdatingLocation()
            case .restricted, .denied:
                permissionDenied = true
            @unknown default:
                break
            }
        }
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                manager.startUpdatingLocation()
            case .denied, .restricted:
                permissionDenied = true
            default:
                break
            }
        }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
            userLocation = locations.last?.coordinate
        }
    }
