//
//  CustomRedPin.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-27.
//


import SwiftUI

struct CustomMapPin: View {
    var isSelected: Bool
    var body: some View {
        Image(systemName: "mappin.circle.fill")
            .font(.system(size: isSelected ? 42 : 26))
            .foregroundColor(isSelected ? .blue : .red)
            .shadow(radius: isSelected ? 6 : 0)
            .scaleEffect(isSelected ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 0.25), value: isSelected)
    }
}
