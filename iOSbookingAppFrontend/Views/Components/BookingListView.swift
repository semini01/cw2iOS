//
//  BookingListView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-13.
//


import SwiftUI

struct BookingListView: View {
    var bookings: [BookingEntity]
    
    var body: some View {
        if bookings.isEmpty {
            emptyState
        } else {
            bookingList
        }
    }
    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "calendar.badge.exclamationmark")
                .resizable()
                .frame(width: 60, height: 60)
                .foregroundColor(.gray.opacity(0.7))
            
            Text("No Bookings Yet")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Your upcoming and past stays will appear here after you make a booking.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var bookingList: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(bookings, id: \.id) { booking in
                    BookingCard(booking: booking)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
    }
}
