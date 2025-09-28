//
//  BookingEntity+CoreDataProperties.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-13.
//
//

public import Foundation
public import CoreData


public typealias BookingEntityCoreDataPropertiesSet = NSSet

extension BookingEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BookingEntity> {
        return NSFetchRequest<BookingEntity>(entityName: "BookingEntity")
    }

    @NSManaged public var checkInDate: Date?
    @NSManaged public var checkOutDate: Date?
    @NSManaged public var hotelName: String?
    @NSManaged public var id: UUID? //booking id
    @NSManaged public var totalPrice: Double
    @NSManaged public var userId: String?
    @NSManaged public var location: String?

}

extension BookingEntity : Identifiable {

}
