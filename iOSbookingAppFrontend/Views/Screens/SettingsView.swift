//
//  SettingsView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-27.
//

import SwiftUI

struct SettingsView: View {
    
    @State private var notificationsEnabled = true
    @State private var faceIDEnabled = true
    @State private var darkModeEnabled = true
    
    @Binding var isLoggedIn: Bool
    @State private var showProfileEdit = false  
    
    var body: some View {
        
        ZStack {
            Color.black.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 25) {
                    
                    Text("Settings")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .padding(.top, 10)
                        .padding(.horizontal)
                    
                    
                    Button(action: { showProfileEdit = true }) {
                        HStack(spacing: 16) {
                            
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(KeychainHelper.shared.getUserName() ?? "EliteStay User")
                                    .foregroundColor(.white)
                                    .font(.headline)
                                
                                Text(KeychainHelper.shared.getUserEmail() ?? "Guest")
                                    .foregroundColor(.gray)
                                    .font(.subheadline)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .padding(.horizontal)
                    .sheet(isPresented: $showProfileEdit) {
                        ProfileEditView()
                    }
                    
                    Text("General")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .padding(.horizontal)
                    
                    VStack(spacing: 20) {
                        settingsToggleRow(icon: "bell.badge.fill", iconColor: .blue, title: "Notifications", isOn: $notificationsEnabled)
                        settingsToggleRow(icon: "faceid", iconColor: .green, title: "Face ID Login", isOn: $faceIDEnabled)
                        settingsToggleRow(icon: "moon.fill", iconColor: .yellow, title: "Dark Mode", isOn: $darkModeEnabled)
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(18)
                    .padding(.horizontal)
                    
                    Text("App Settings")
                        .foregroundColor(.gray)
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(spacing: 18) {
                        navigationRow(icon: "globe", iconColor: .blue, title: "Language")
                        navigationRow(icon: "shield.fill", iconColor: .blue, title: "Privacy & Security")
                        navigationRow(icon: "questionmark.circle.fill", iconColor: .blue, title: "Help & Support")
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(18)
                    .padding(.horizontal)
                    
    
                    Button(action: logoutUser) {
                        Text("Log Out")
                            .foregroundColor(.red)
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(18)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                    
                }
            }
        }
    }

    private func logoutUser() {
        KeychainHelper.shared.logout()
        withAnimation { isLoggedIn = false }
    }
}

private func settingsToggleRow(
    icon: String,
    iconColor: Color,
    title: String,
    isOn: Binding<Bool>
) -> some View {
    
    HStack {
        Image(systemName: icon)
            .foregroundColor(iconColor)
            .font(.title2)
            .frame(width: 32)
        
        Text(title)
            .foregroundColor(.white)
        
        Spacer()
        
        Toggle("", isOn: isOn)
            .labelsHidden()
    }
}

private func navigationRow(icon: String, iconColor: Color, title: String) -> some View {
    HStack {
        Image(systemName: icon)
            .foregroundColor(iconColor)
            .font(.title2)
            .frame(width: 32)
        
        Text(title)
            .foregroundColor(.white)
        
        Spacer()
        
        Image(systemName: "chevron.right")
            .foregroundColor(.gray)
    }
}

#Preview {
    SettingsView(isLoggedIn: .constant(true))
}
