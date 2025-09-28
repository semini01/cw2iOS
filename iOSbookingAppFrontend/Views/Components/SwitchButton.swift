//
//  SegmentButton.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-13.
//


import SwiftUI

struct SwitchButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.callout.bold())
                .foregroundColor(isSelected ? .white : .gray)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            isSelected
                            ? Color.white.opacity(0.25)
                            : Color.white.opacity(0.10)
                        )
                )
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}
