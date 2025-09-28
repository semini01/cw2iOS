//
//  BookingsView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-07.
//

import SwiftUI

struct BookingsView: View {
    @StateObject private var bookingVM = BookingViewModel()
    @State private var selectedTab = 0
    @State private var currentUserId = KeychainHelper.shared.getUserId()
    
    var body: some View {
        VStack(spacing: 0) {
            
          
            Text("Your Bookings")
                .font(.title2.bold())
                .foregroundColor(.white)
                .padding(.top, 20)
                .padding(.bottom, 10)//20

   
            HStack(spacing: 0) {
                SwitchButton(title: "Upcoming", isSelected: selectedTab == 0) {
                    selectedTab = 0
                }
                SwitchButton(title: "Past", isSelected: selectedTab == 1) {
                    selectedTab = 1
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)

        
            if selectedTab == 0 {
                BookingListView(bookings: bookingVM.upcoming)
            } else {
                BookingListView(bookings: bookingVM.past)
            }

            Spacer()
        }
        .background(Color.black.ignoresSafeArea())
        
        .onChange(of: currentUserId) { oldValue, newValue in
            Task { await bookingVM.fetchBookings() }
        }
        
        .onAppear {
            currentUserId = KeychainHelper.shared.getUserId()
            Task { await bookingVM.fetchBookings() }
        }
    }
}

