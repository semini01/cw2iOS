//
//  MainContainerView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-19-12.
//



import SwiftUI

struct MainContainerView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("🏨 Welcome to EliteStay!")
                    .font(.largeTitle.bold())
                    .foregroundColor(.blue)
                
                Text("This is your main dashboard after login.")
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                .buttonStyle(.borderedProminent)
                
                Button("Logout") {
                    KeychainHelper.shared.deleteToken()
                    print("🔒 Token deleted. Logging out...")
                    
                }
                .buttonStyle(.bordered)
            }
            .navigationTitle("EliteStay Dashboard")
        }
    }
}

#Preview {
    MainContainerView()
}
