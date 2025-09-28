//
//  ScheduleView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-28.
//
import SwiftUI

struct ScheduleView: View {
    let guide: Guide
    
    @State private var selectedTour: Tour? = nil
    @State private var selectedTime: String? = nil
    @State private var selectedDate: Date = Date()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        
                      
                        VStack(alignment: .leading, spacing: 6) {
                            Text(guide.name)
                                .font(.largeTitle.bold())
                            
                            Text(guide.specialty)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 10)
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Select a Date")
                                .font(.headline)
                            
                            DatePicker(
                                "",
                                selection: $selectedDate,
                                displayedComponents: [.date]
                            )
                            .datePickerStyle(.graphical)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.08), radius: 8)
                        )
                        .padding(.horizontal)
                        
                    
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(guide.tours) { tour in
                                TourCardStyled(
                                    tour: tour,
                                    selectedTour: $selectedTour,
                                    selectedTime: $selectedTime
                                )
                            }
                        }
                        .padding(.horizontal)
                        
                        Spacer().frame(height: 100)
                    }
                }
                
                VStack {
                    Spacer()
                    
                    Button(action: bookNow) {
                        Text(selectedTime == nil ? "Select a Time" : "Confirm Booking")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(selectedTime == nil ? Color.gray : Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .disabled(selectedTime == nil)
                    .padding()
                }
            }
            .navigationTitle("Tour Booking")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    func bookNow() {
        guard let tour = selectedTour, let time = selectedTime else { return }
        
        // Convert time string into hour/minute
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        guard let timeOnly = formatter.date(from: time) else { return }
        
        // Merge date + time
        var components = Calendar.current.dateComponents([.year, .month, .day], from: selectedDate)
        let timeComponents = Calendar.current.dateComponents([.hour, .minute], from: timeOnly)
        components.hour = timeComponents.hour
        components.minute = timeComponents.minute
        
        let finalDate = Calendar.current.date(from: components) ?? selectedDate
        
        
        EventKitManager().addTourEvent(
            tourName: tour.title,
            guideName: guide.name,
            date: finalDate,
            timeSlot: time
        )
        
       
        NotificationManager.shared.sendTourNotification(
            tour: tour.title,
            guide: guide.name,
            time: time
        )
        
        print("BOOKED: \(tour.title) @ \(time) on \(finalDate) with \(guide.name)")
    }
}
