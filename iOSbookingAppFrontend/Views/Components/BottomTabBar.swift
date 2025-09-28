//
//  BottomTabBar.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-25.
//


import SwiftUI

struct BottomTabBar: View {
    @State private var selectedTab: Tab = .home
    @Binding var isLoggedIn: Bool//for settings preview
    
    enum Tab {
        case home, bookings, tourGuidance, Settings,maps
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            DashboardView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(Tab.home)
            
            BookingsView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Bookings")
                }
                .tag(Tab.bookings)
            
            TourGuideView()
                .tabItem {
                    Image(systemName: "person.fill.viewfinder")
                    Text("Tour Guidance")
                }
                .tag(Tab.tourGuidance)
            
//            SettingsView(isLoggedIn: $isLoggedIn)
//                .tabItem {
//                    Image(systemName: "gearshape.fill")
//                    Text("Settings")
//                }
//                .tag(Tab.Settings)
            
            HotelMapView ()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Hotels Map")
                }
                .tag(Tab.maps)
            
            SettingsView(isLoggedIn: $isLoggedIn)     
                            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                            .tag(Tab.Settings)
            
        }
        .accentColor(.blue)
    }
}
#Preview {
    BottomTabBar(isLoggedIn: .constant(true))
}
