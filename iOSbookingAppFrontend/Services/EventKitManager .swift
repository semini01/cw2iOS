//
//  EventKitManager.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-20.
//


import EventKit

@MainActor
class EventKitManager {
    private let eventStore = EKEventStore()
    
    //to request calender access
    func requestAccess(completion: @escaping (Bool) -> Void) {
        let status = EKEventStore.authorizationStatus(for: .event)
           print(" Calendar authorization status: \(status.rawValue)")
        
        if #available(iOS 17.0, *) {
                    eventStore.requestFullAccessToEvents { granted, error in
                        if let error = error {
                            print(" Calendar permission error:", error.localizedDescription)
                        }
                        DispatchQueue.main.async { completion(granted) }
                    }
                } else {
                    eventStore.requestAccess(to: .event) { granted, error in
                        if let error = error {
                            print(" Calendar permission error:", error.localizedDescription)
                        }
                        DispatchQueue.main.async { completion(granted) }
                    }
                }
            }

    func addBookingEvent(_ booking: Booking) {
        Task {
            do {
                guard let calendar = eventStore.defaultCalendarForNewEvents else {
                    print(" No writable calendar available.")
                    return
                }
               
                            let checkInTime = setTime(booking.checkInDate, hour: 14, minute: 0)
                            let checkOutTime = setTime(booking.checkOutDate, hour: 11, minute: 0)
                
                let event = EKEvent(eventStore: eventStore)
                event.title = "Stay at \(booking.hotelName)"
                event.location = booking.location
                event.startDate = checkInTime
                event.endDate = checkOutTime
                event.calendar = calendar
                
                
                try eventStore.save(event, span: .thisEvent)
                print(" Booking added to Calendar successfully.")
            } catch {
                print(" Error saving event: \(error.localizedDescription)")
            }
        }
    }
    
    private func setTime(_ date: Date, hour: Int, minute: Int) -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? date
    }

    
    /// Helper method to actually create and save the event
    private func saveBookingEvent(_ booking: Booking) {
        let event = EKEvent(eventStore: eventStore)
        event.title = "Stay at \(booking.hotelName)"
        event.location = booking.location
        event.startDate = booking.checkInDate
        event.endDate = booking.checkOutDate
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        do {
            try eventStore.save(event, span: .thisEvent)
            print("Booking added to Calendar successfully.")
        } catch {
            print("❌ Error saving event: \(error.localizedDescription)")
        }
    }
    
    func addTourEvent(tourName: String, guideName: String, date: Date, timeSlot: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        
        // Extract hour/minute from the time slot
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        if let slotDate = formatter.date(from: timeSlot) {
            let slotComps = Calendar.current.dateComponents([.hour, .minute], from: slotDate)
            comps.hour = slotComps.hour
            comps.minute = slotComps.minute
        }
        
        guard let startDate = Calendar.current.date(from: comps) else {
            print("Could not parse slot \(timeSlot)")
            return
        }
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "\(tourName) with \(guideName)"
        event.startDate = startDate
        event.endDate = startDate.addingTimeInterval(2 * 3600)
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        do {
            try eventStore.save(event, span: .thisEvent)
            print("Tour added to Calendar")
        } catch {
            print(" Error saving tour: \(error.localizedDescription)")
        }
    }
    
    
}
