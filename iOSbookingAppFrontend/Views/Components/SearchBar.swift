//
//  SearchBar.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-02.
//

import SwiftUI

struct SearchBar: View {
    var placeholder: String
    @Binding var text: String
    var onSearch: () -> Void = {}
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField(placeholder, text: $text)
                .foregroundColor(.white)
                .disableAutocorrection(true)
                .textInputAutocapitalization(.never)
                .onSubmit {
                    onSearch()
                }
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 45)
        .background(Color.white.opacity(0.15))
        .cornerRadius(12)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        SearchBar(placeholder: "Search...", text: .constant(""))
            .padding()
    }
    .preferredColorScheme(.dark)
}
