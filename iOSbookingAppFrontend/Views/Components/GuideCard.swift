//
//  GuideCard.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-26.
//

import SwiftUI


struct GuideCard: View {
    let guide: Guide
    let onScheduleTap: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: guide.image)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundColor(.white)
                .background(Color.gray.opacity(0.3))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 6) {
                Text(guide.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(guide.specialty)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.subheadline)
                    Text(String(format: "%.1f", guide.rating))
                        .foregroundColor(.white)
                }
            }
            Spacer()
            
            Button("Schedule", action: onScheduleTap)
                .font(.subheadline.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
    }
}




struct TourCardStyled: View {
    let tour: Tour
    
    @Binding var selectedTour: Tour?
    @Binding var selectedTime: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text(tour.title)
                .font(.headline)
            
            Text("Price: $\(Int(tour.price))")
                .foregroundColor(.red)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 10) {
                ForEach(tour.timeSlots, id: \.self) { slot in
                    TimeSlotPill(
                        text: slot,
                        isSelected: selectedTour?.id == tour.id && selectedTime == slot
                    )
                    .onTapGesture {
                        selectedTour = tour
                        selectedTime = slot
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.08), radius: 8)
        )
    }
}


struct TimeSlotPill: View {
    let text: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Text(text)
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.green.opacity(0.2) : Color(.systemGray6))
                )
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
        }
    }
}
