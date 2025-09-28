//
//  RootView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-11.
//

import SwiftUI
struct RootView: View {
    @Binding var isLoggedIn: Bool
    @Binding var didSeeWelcome: Bool
    
    var body: some View {
        Group {
            if !didSeeWelcome {
            WelcomeView(isLoggedIn: $isLoggedIn, didSeeWelcome: $didSeeWelcome)
        } else if !isLoggedIn {
            LoginView(isLoggedIn: $isLoggedIn) }
            else {
                //DashboardView()
                BottomTabBar(isLoggedIn: $isLoggedIn)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: didSeeWelcome)
                .animation(.easeInOut(duration: 0.3), value: isLoggedIn)
            }
}
#Preview {
    RootView(isLoggedIn: .constant(false), didSeeWelcome: .constant(false)) }
