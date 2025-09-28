//
//  Booking.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-20.
//



//import Foundation
//
//struct Booking: Codable, Identifiable {
//    let id: String
//    let hotelId: String
//    let roomId: String
//    let checkInDate: Date
//    let checkOutDate: Date
//    let totalPrice: Double
//    let hotelName: String?
//    let location: String?
//    
//    enum CodingKeys: String, CodingKey {
//        case id = "id"
//        case hotelId, roomId, checkInDate, checkOutDate, totalPrice, hotelName, location
//    }
//}
import Foundation

// MARK: - Booking Model
struct Booking: Codable, Identifiable {
    let id: String
    let hotelName: String
    let location: String
    let checkInDate: Date
    let checkOutDate: Date
    let totalPrice: Double
    
    enum CodingKeys: String, CodingKey {
        case id
        case hotelName
        case location
        case checkInDate
        case checkOutDate
        case totalPrice
    }
}

