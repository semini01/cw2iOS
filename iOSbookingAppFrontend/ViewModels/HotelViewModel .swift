//
//  HotelViewModel.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-18.
//
import Foundation

@MainActor
class HotelViewModel: ObservableObject {
    @Published var hotels: [Hotel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func fetchHotels() {
        isLoading = true
        APIService.shared.fetchHotels { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let hotels):
                    self.hotels = hotels
                    print(" Loaded \(hotels.count) hotels.")
                case .failure(let error):
                    self.errorMessage = "Failed to load hotels: \(error.localizedDescription)"
                    print(" \(error.localizedDescription)")
                }
            }
        }
    }
}
