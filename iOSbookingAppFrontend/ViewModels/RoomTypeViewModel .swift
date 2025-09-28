//
//  RoomTypeViewModel.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-07.

import Foundation

@MainActor
class RoomTypeViewModel: ObservableObject {
    @Published var rooms: [RoomType] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let baseURL =  "http://172.20.10.3:5000/api" //"http://192.168.1.33:5000/api"
    
    func fetchRooms(for hotelId: String) {
        guard let url = URL(string: "\(baseURL)/roomtypes/hotel/\(hotelId)") else {
            print(" Invalid URL")
            return
        }

        print(" Fetching rooms from: \(url)")

        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
            }

            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
                print(" Request error:", error.localizedDescription)
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    self.errorMessage = "No data received"
                }
                print(" No data")
                return
            }

            // Try decoding
            do {
                let decoded = try JSONDecoder().decode([RoomType].self, from: data)
                DispatchQueue.main.async {
                    self.rooms = decoded
                    print(" Loaded \(decoded.count) room types")
                }
            } catch {
                print(" Decoding error:", error)
                if let raw = String(data: data, encoding: .utf8) {
                    print(" Raw JSON:", raw)
                }
                DispatchQueue.main.async {
                    self.errorMessage = "Failed to decode response"
                }
            }
        }.resume()
    }
}
