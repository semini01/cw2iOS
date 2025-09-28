//
//  NotificationManager.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-08-21.
//


import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    override private init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, err in
            if let err = err {
                print(" Notification permission error: \(err.localizedDescription)")
            } else {
                print(granted ? " Notifications allowed" : " Notifications denied")
            }
        }
    }
    
    func sendBookingNotifications(for booking: Booking) {
        scheduleImmediateBookingNotification(for: booking)
        scheduleReminderBeforeCheckIn(for: booking)
    }
    
    
    private func scheduleImmediateBookingNotification(for booking: Booking) {
        let content = UNMutableNotificationContent()
        content.title = "Booking Confirmed"
        
        let hotelName = booking.hotelName
        let location = booking.location
        
        content.body = "Your stay at \(hotelName) in \(location) is booking confirmed!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(
            identifier: booking.id + "-immediate",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Notification error: \(error.localizedDescription)")
            } else {
                print(" Booking notification scheduled")
            }
        }
    }
    
   
    private func scheduleReminderBeforeCheckIn(for booking: Booking) {
        let checkIn = booking.checkInDate
        let reminderDate = Calendar.current.date(byAdding: .hour, value: -24, to: checkIn) ?? checkIn
        
        let content = UNMutableNotificationContent()
        content.title = " Reminder: Your stay starts tomorrow"
        
        let hotelName = booking.hotelName
        content.body = "Your stay at \(hotelName) starts soon. Have a great trip!"

        content.sound = .default
        
        let trigger: UNNotificationTrigger
        if reminderDate > Date() {
            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
            trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        } else {
            trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        }
        
        let request = UNNotificationRequest(
            identifier: booking.id + "-reminder24h",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print(" 24h reminder error: \(error.localizedDescription)")
            } else {
                print(" 24h reminder scheduled")
            }
        }
    }
    
    
    func sendTourNotification(tour: String, guide: String, time: String) {
        let content = UNMutableNotificationContent()
        content.title = "Tour Confirmed"
        content.body = "\(tour) with \(guide) at \(time)"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
        print(" Tour notification scheduled")
    }
    
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }
}
