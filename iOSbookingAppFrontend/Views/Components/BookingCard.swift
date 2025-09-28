//
//  BookingCard.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-13.
//


import SwiftUI

struct BookingCard: View {
    var booking: BookingEntity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            
            Text(booking.hotelName ?? "Hotel")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
    
            HStack(spacing: 6) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.orange)
                Text(booking.location ?? "")
                    .foregroundColor(.gray)
            }
            
            Divider().background(Color.white.opacity(0.15))
      
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)
                    Text("Check-in: \(formatDate(booking.checkInDate))")
                        .foregroundColor(.white)
                }
                
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)
                    Text("Check-out: \(formatDate(booking.checkOutDate))")
                        .foregroundColor(.white)
                }
            }
 
            HStack(spacing: 6) {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundColor(.orange)
                Text(String(format: "Total: $%.2f", booking.totalPrice))
                    .font(.headline)
                    .foregroundColor(.orange)
            }
                        
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
        )
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 12, x: 0, y: 6)
        .padding(.vertical, 6)
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date else { return "-" }
        let df = DateFormatter()
        df.dateFormat = "d MMM yyyy"
        return df.string(from: date)
    }
}
