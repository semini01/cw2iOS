//
//  HotelMapView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-17.

import SwiftUI
import MapKit

extension Hotel {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct HotelMapView: View {
    @StateObject private var hotelVM = HotelViewModel()
    
    //@ObservedObject private var locationManager = LocationManager()
    
    @StateObject private var locationManager = LocationManager()//to track real loc
    
    @State private var camera = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612),
            span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
        )
    )
    
    @State private var selectedHotel: Hotel?
    
    var body: some View {
        ZStack {
            if hotelVM.isLoading {
                ProgressView("Loading hotels...")
            } else if let error = hotelVM.errorMessage {
                Text("Error: \(error)")
                    .foregroundColor(.red)
            }  else{
                
                Map(position: $camera) {
                    
                    
                    ForEach(hotelVM.hotels) { hotel in
                        let isSelected = (selectedHotel?.id == hotel.id)
                        
                        Annotation(hotel.name, coordinate: hotel.coordinate) {
                            VStack(spacing: 4) {
                                CustomMapPin(isSelected: isSelected)
                                Text(hotel.name)
                                    .font(.caption2)
                                    .foregroundColor(.black.opacity(isSelected ? 1 : 0.4))
                            }
                            .onTapGesture {
                                withAnimation {
                                    selectedHotel = hotel
                                }
                            }
                        }
                    }
                    if locationManager.userLocation != nil {
                                            UserAnnotation()
                            }
                }
                .ignoresSafeArea()
            }
        }
        .onAppear {
            hotelVM.fetchHotels()
            locationManager.requestLocationAccess()
        }
        .sheet(item: $selectedHotel) { hotel in
            HotelDetailView(hotel: hotel)
        }
    }
}
