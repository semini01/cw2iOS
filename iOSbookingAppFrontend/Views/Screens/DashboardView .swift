//
//  DashboardView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-07.
//


import SwiftUI

struct DashboardView: View {
    @State private var searchText = ""
    @StateObject private var hotelVM = HotelViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                Color.black.ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        
                       
                        Text("EliteStay")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                            .padding(.top, 20)
                        
                       
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            
                            TextField("Search hotels, cities...", text: $searchText)
                                .foregroundColor(.white)
                        }
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(14)
                        .shadow(color: .black.opacity(0.6), radius: 6)
                        
                        
                       
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                FilterChip(title: "4.5+") { searchText = "4.5" }
                                FilterChip(title: "Colombo") { searchText = "Colombo" }
                                FilterChip(title: "Kandy") { searchText = "Kandy" }
                               // FilterChip(title: "Pool") { searchText = "Pool" }
                               // FilterChip(title: "Beachfront") { searchText = "Beach" }
                            }
                        }
                        
                        
                       
                        Menu {
                            Button("Price: Low to High") {
                                hotelVM.hotels.sort { ($0.price ?? 0) < ($1.price ?? 0) }
                            }
                            Button("Price: High to Low") {
                                hotelVM.hotels.sort { ($0.price ?? 0) > ($1.price ?? 0) }
                            }
                            Button("Top Rated") {
                                hotelVM.hotels.sort { ($0.rating ?? 0.0) > ($1.rating ?? 0.0) }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.up.arrow.down.circle.fill")
                                Text("Sort").fontWeight(.medium)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(12)
                        }
                        
                        
                        
                        SectionHeader(title: "Top Rated")
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 16) {
                                ForEach(hotelVM.hotels.filter { ($0.rating ?? 0) >= 4.5 }) { hotel in
                                    NavigationLink(destination: HotelDetailView(hotel: hotel)) {
                                        HotelCardView(hotel: hotel)
                                            .frame(width: 345)
                                            .cornerRadius(16)
                                            .shadow(color: .black.opacity(0.5), radius: 12, x: 0, y: 6)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        
                       
                        SectionHeader(title: "Featured Hotels")
                        
                        if hotelVM.isLoading {
                            ProgressView("Loading hotels…")
                                .foregroundColor(.white)
                                .padding()
                        }
                        else if let error = hotelVM.errorMessage {
                            Text("loading hotels error :\(error)")
                                .foregroundColor(.red)
                                .padding()
                        }
                        else {
                            LazyVStack(spacing: 18) {
                                ForEach(filteredHotels) { hotel in
                                    NavigationLink(destination: HotelDetailView(hotel: hotel)) {
                                        HotelCardView(hotel: hotel)
                                            .cornerRadius(16)
                                            .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 5)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        Spacer(minLength: 80)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 10)
                }
            }
            .onAppear {
                hotelVM.fetchHotels()
            }
            .navigationBarBackButtonHidden(true)
        }
    }
    
    var filteredHotels: [Hotel] {
        hotelVM.hotels.filter { hotel in
            searchText.isEmpty ||
            hotel.name.localizedCaseInsensitiveContains(searchText) ||
            (hotel.city ?? "").localizedCaseInsensitiveContains(searchText) ||
            hotel.facilities?.contains(where: { $0.localizedCaseInsensitiveContains(searchText) }) == true
        }
    }
}



struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.title3.bold())
            .foregroundColor(.white)
            .padding(.top, 6)
    }
}



struct FilterChip: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.15))
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}



#Preview {
    DashboardView()
        .preferredColorScheme(.dark)
}
