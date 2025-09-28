//
//  HotelDetailView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-08-12.
//


import SwiftUI
import MapKit

struct HotelDetailView: View {
    let hotel: Hotel
    @State private var showConfirmation = false
    
    
    @State private var pulse = false
    @State private var showRooms = false
    @State private var selectedRoomId: String? = nil
    @State private var animateButton = false
    @StateObject private var roomVM = RoomTypeViewModel()
    
    @State private var goToConfirmation = false
    @State private var selectedBooking: Booking?
    
    @State private var checkInDate: Date = Date()
    @State private var checkOutDate: Date = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    @StateObject private var bookingVM = BookingViewModel()
    private let eventKitManager = EventKitManager()
    
    @State private var travelTimeText: String = ""
    @State private var travelDistanceText: String = ""
    @State private var isLoadingRoute: Bool = false
    @State private var routeError: String? = nil
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                
                Text(hotel.name)
                    .font(.title.bold())
                    .foregroundColor(.white)
                    .padding(.top, 20)
                    .padding(.horizontal)
                
              
                if let imageUrl = hotel.imageUrl, let url = URL(string: imageUrl) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.horizontal)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.3))
                            .frame(height: 220)
                            .overlay(ProgressView())
                            .padding(.horizontal)
                    }
                }
                
               
                HStack(alignment: .center, spacing: 8) {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundColor(.red)
                    Text(hotel.city ?? "Unknown City")
                        .foregroundColor(.gray)
                        .font(.subheadline)
                }
                .padding(.horizontal)
                
               
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        let ratingValue = Int((hotel.rating ?? 0).rounded())
                        ForEach(0..<5, id: \.self) { index in
                            let filled = index < ratingValue
                            Image(systemName: filled ? "star.fill" : "star")
                                .foregroundColor(filled ? .yellow : .gray)
                                .font(.caption)
                        }
                        Text(String(format: "%.1f", hotel.rating ?? 0.0))
                            .foregroundColor(.gray)
                            .font(.subheadline)
                    }
                    
                    Text("$\(hotel.price ?? 0) / night")
                        .foregroundColor(.orange)
                        .font(.headline)
                }
                .padding(.horizontal)
                
                Divider().background(Color.gray.opacity(0.6))
                    .padding(.horizontal)
                
                
                if let facilities = hotel.facilities, !facilities.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Facilities")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(facilities, id: \.self) { facility in
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text(facility)
                                        .foregroundColor(.white)
                                        .font(.subheadline)
                                    Spacer()
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                Divider().background(Color.gray.opacity(0.6))
                    .padding(.horizontal)
                
               
                Button(action: {
                    showRooms.toggle()
                }) {
                    HStack {
                        Text("View Room Types")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: "chevron.right")
                            .foregroundColor(.white)
                            .font(.headline)
                    }
                    .padding()
                    .frame(height: 55)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.2)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .scaleEffect(pulse ? 1.02 : 1.0)
                    .shadow(color: Color.gray.opacity(0.4), radius: pulse ? 10 : 4, x: 0, y: 3)
                    .onAppear {
                        withAnimation(Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                            pulse.toggle()
                        }
                    }
                }
                .padding(.horizontal)
                
                
                BookingDatesView(checkInDate: $checkInDate, checkOutDate: $checkOutDate)
                
                let nights = Calendar.current.dateComponents([.day], from: checkInDate, to: checkOutDate).day ?? 1
                Text("Total: $\(Double(nights) * (hotel.price ?? 0), specifier: "%.2f")")
                    .foregroundColor(.orange)
                    .font(.headline)
                    .padding(.horizontal)
                
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Location")
                        .font(.headline)
                        .foregroundColor(.white)
                    Map(initialPosition: .region(
                        MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: hotel.latitude, longitude: hotel.longitude),
                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                        )
                    )) {
                        Marker(
                            hotel.name,
                            coordinate: CLLocationCoordinate2D(latitude: hotel.latitude, longitude: hotel.longitude)
                        )
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                
                
               
                if isLoadingRoute {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text("Calculating route...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                } else if let routeError = routeError {
                    //Text("Could not load route: \(routeError)")
//                        .font(.footnote)
//                        .foregroundColor(.red)
//                        .padding(.horizontal)
                } else if !travelTimeText.isEmpty && !travelDistanceText.isEmpty {
                    HStack(spacing: 16) {
                        Label(travelTimeText, systemImage: "car.fill")
                            .foregroundColor(.blue)
                        
                        Label(travelDistanceText, systemImage: "location.fill")
                            .foregroundColor(.gray)
                    }
                    .font(.subheadline)
                    .padding(.horizontal)
                }
                
                
                Button(action: {
                    Task { await handleBooking() }
                    showConfirmation = true
                }) {
                    Text("Book Now")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
                
            }
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear { calculateTravelInfo() }
        .sheet(isPresented: $showRooms) {
            RoomTypesView(hotelId: hotel.id, selectedRoomId: $selectedRoomId)
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Booking"),
                  message: Text(alertMessage),
                  dismissButton: .default(Text("OK")))
        }
    }
    
    
    func openInMaps(hotel: Hotel) {
        let coordinate = CLLocationCoordinate2D(latitude: hotel.latitude, longitude: hotel.longitude)
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = hotel.name
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }
    
    private func handleBooking() async {
        
        guard let roomId = selectedRoomId else {
            alertMessage = "Please select a room type."
            showAlert = true
            return
        }
        
        guard checkInDate < checkOutDate else {
            alertMessage = "Check-Out must be after Check-In."
            showAlert = true
            return
        }
        
        print("Booking with roomId:", roomId)
        
        let nights = Calendar.current.dateComponents([.day], from: checkInDate, to: checkOutDate).day ?? 1
        let pricePerNight = hotel.price ?? 0
        let totalPrice = Double(nights) * pricePerNight
        
        print(" Creating booking for \(hotel.name)...")
        print(" Nights: \(nights), Total Price: \(totalPrice)")
        
        
        await bookingVM.createBooking(
            hotelId: hotel.id,
            roomId: roomId,
            checkInDate: checkInDate,
            checkOutDate: checkOutDate,
            totalPrice: totalPrice
        )
        
        
        if let booking = bookingVM.booking {
            
            NotificationManager.shared.sendBookingNotifications(for: booking)
            
            // Add calendar event
            eventKitManager.requestAccess { granted in
                if granted {
                    eventKitManager.addBookingEvent(booking)
                } else {
                    print("Calendar permission denied — event not added.")
                }
            }
            
            
            print(" Booking confirmed for \(booking.hotelName)")
            
            alertMessage = " Booking created successfully!"
        } else if let msg = bookingVM.errorMessage, msg.lowercased().contains("success") {
            alertMessage = "Booking created successfully!"
        } else {
            alertMessage = bookingVM.errorMessage ?? "Booking failed. Please try again."
        }
        
        showAlert = true
    }
    
}
extension HotelDetailView {
    
    private func calculateTravelInfo() {
        
        guard travelTimeText.isEmpty && travelDistanceText.isEmpty else { return }
        
        isLoadingRoute = true
        routeError = nil
        
        let request = MKDirections.Request()
        
        request.source = MKMapItem.forCurrentLocation()
        request.destination = MKMapItem(placemark: MKPlacemark(
            coordinate: hotel.coordinate
        ))
        request.transportType = .automobile
        
        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            DispatchQueue.main.async {
                
                isLoadingRoute = false
                
                if let error = error {
                    routeError = error.localizedDescription
                    return
                }
                
                guard let route = response?.routes.first else {
                    routeError = "No route found."
                    return
                }
                
                let minutes = route.expectedTravelTime / 60
                let km = route.distance / 1000
                
                travelTimeText = String(format: "%.0f min drive", minutes)
                travelDistanceText = String(format: "%.1f km away", km)
            }
        }
        
    }
}

