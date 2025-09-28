//
//  WelcomeView.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-08-07.
//

import SwiftUI

struct WelcomeView: View {
 
    @Binding var isLoggedIn: Bool
    @Binding var didSeeWelcome: Bool

    @State private var isAnimating = false
    @State private var navigateToLogin = false
    
    var body: some View {
        ZStack {
         
            Image("BGimageForWelcomeScreen")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack {
                Spacer()

                VStack(spacing: 10) {
                    Image(systemName: "building.2.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .foregroundColor(.white)
                        .shadow(radius: 8)
                        .scaleEffect(isAnimating ? 1.0 : 0.8)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                                   value: isAnimating)
                    
                    Text("Welcome to EliteStay")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 2)
                    
                    Text("Find and book your perfect stay with ease")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding(.bottom, 60)
                
                Spacer()

                AnimatedGlassButton(
                    title: "Get Started",
                    width: 240,
                    height: 55,
                    cornerRadius: 14,
                    fontSize: 18,
                    fontWeight: .medium
                ) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        didSeeWelcome = true
                    }
                }
                .padding(.bottom, 80)
            }
        }
        .onAppear {
            isAnimating = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    didSeeWelcome = true
                }
            }
        }
    }
}

#Preview {
    WelcomeView(isLoggedIn: .constant(false), didSeeWelcome: .constant(false))
}
