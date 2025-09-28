//
//  BookingViewModel.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-18.
//

import Foundation
import CoreData

@MainActor
final class BookingViewModel: ObservableObject {
    @Published var booking: Booking?
    @Published var bookings: [BookingEntity] = []
    
    @Published var upcoming: [BookingEntity] = []
    @Published var past: [BookingEntity] = []
    
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    private let context = PersistenceController.shared.container.viewContext
    
    func createBooking(
        hotelId: String,
        roomId: String,
        checkInDate: Date,
        checkOutDate: Date,
        totalPrice: Double)
    async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = KeychainHelper.shared.getUserId() else {
                    self.errorMessage = "User not logged in"
                    return
                }
        
        await withCheckedContinuation { continuation in
            APIService.shared.createBooking(
                hotelId: hotelId,
                roomId: roomId,
                checkInDate: checkInDate,
                checkOutDate: checkOutDate,
                totalPrice: totalPrice
            ) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let booking):
                        self.booking = booking
                      //  self.saveToCoreData(from: booking)
                        
                        
                        self.saveToCoreData(from: booking, userId: userId)
                        // refresh bookings in UI
                        Task { await self.fetchBookings() }

                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                    continuation.resume()
                }
            }
        }
    }
    
    
    
    func fetchBookings() async {
        isLoading = true
        defer { isLoading = false }
        
        guard let userId = KeychainHelper.shared.getUserId() else {
            bookings = []
            upcoming = []
            past = []
            return
        }
            
        do {
                   let request: NSFetchRequest<BookingEntity> = BookingEntity.fetchRequest()
                   request.predicate = NSPredicate(format: "userId == %@", userId)
                   request.sortDescriptors = [
                       NSSortDescriptor(keyPath: \BookingEntity.checkInDate, ascending: true)
                   ]
                   
                   let results = try context.fetch(request)
                   self.bookings = results
                   
                   let now = Date()
                   
                
                   self.upcoming = results.filter { ($0.checkInDate ?? now) >= now }
                   self.past = results.filter { ($0.checkInDate ?? now) < now }
                   
            
        } catch {
            self.errorMessage = "Fetch failed: \(error.localizedDescription)"
        }
    }
    
   
    private func saveToCoreData(from booking: Booking, userId: String) {
        let entity = BookingEntity(context: context)

        entity.id = UUID(uuidString: booking.id) ?? UUID()
                entity.userId = userId
                entity.hotelName = booking.hotelName
                entity.location = booking.location
               // entity.city = booking.city
                entity.checkInDate = booking.checkInDate
                entity.checkOutDate = booking.checkOutDate
                entity.totalPrice = booking.totalPrice
        
        do { try context.save() } catch {
            print(" CoreData save error:", error.localizedDescription)
        }
    }
    
    private func syncCoreData(with apiBookings: [Booking]) {
        guard let userId = KeychainHelper.shared.getUserId() else { return }
        
        for booking in apiBookings {
            
            let request: NSFetchRequest<BookingEntity> = BookingEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@ AND userId == %@", booking.id, userId)
            
            if let existing = try? context.fetch(request).first {
                // Update
                existing.hotelName = booking.hotelName
                existing.location = booking.location
                existing.checkInDate = booking.checkInDate
                existing.checkOutDate = booking.checkOutDate
                existing.totalPrice = booking.totalPrice
            } else {
                // Insert new
                let new = BookingEntity(context: context)
                new.id = UUID(uuidString: booking.id) ?? UUID()
                new.userId = userId
                new.hotelName = booking.hotelName
                new.location = booking.location
                new.checkInDate = booking.checkInDate
                new.checkOutDate = booking.checkOutDate
                new.totalPrice = booking.totalPrice
            }
        }
        try? context.save()
    }
  
    func isConnectedToInternet() async -> Bool { return true }
}
extension BookingViewModel {
    static func clearLocalCache() {
        let context = PersistenceController.shared.container.viewContext
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = BookingEntity.fetchRequest()

        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)

        do {
            try context.execute(deleteRequest)
            try context.save()
            print("CoreData cleaned — old user bookings removed.")
        } catch {
            print(" Failed to clear old bookings: \(error.localizedDescription)")
        }
    }
}
