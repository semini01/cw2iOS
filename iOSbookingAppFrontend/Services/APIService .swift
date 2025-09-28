//
//  APIService.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-06.
//

import Foundation

struct BookingResponse: Codable {
    let message: String?
    let booking: Booking
}

class APIService {
    static let shared = APIService()
    
    private let baseURL = "http://172.20.10.3:5000/api" //"http://192.168.1.33:5000/api" 
    
   
    func login(email: String, password: String, completion: @escaping (Result<LoginResponse, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/auth/login") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["email": email, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let data = data else {
                    completion(.failure(NSError(domain: "NoData", code: -1,userInfo: nil)))
                    return
                }
            
            do {
                let response = try JSONDecoder().decode(LoginResponse.self, from: data)
                
                //  Save token + userId for future requests
                KeychainHelper.shared.saveToken(response.token)
                KeychainHelper.shared.saveUserId(response.user.id)
                print("Saved token and userId to Keychain")
                completion(.success(response))
            } catch {
                print(" Login decode failed:", error)
                if let raw = String(data: data, encoding: .utf8) {
                    print(" Raw response:", raw)
                }
                completion(.failure(error))
            }
        }.resume()
    }
    
    
    func signup(name: String, email: String, password: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/auth/signup") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "name": name,
            "email": email,
            "password": password
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            do {
                let response = try JSONDecoder().decode(LoginResponse.self, from: data)
                KeychainHelper.shared.saveToken(response.token)
                UserDefaults.standard.set(response.user.id, forKey: "userId")
                completion(.success(response.token))
            } catch {
                if let jsonString = String(data: data, encoding: .utf8) {
                    print(" Signup decode failed. Raw response:", jsonString)
                }
                completion(.failure(error))
            }
        }.resume()
    }
    
    
    func fetchHotels(completion: @escaping (Result<[Hotel], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/hotels") else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            do {
                let hotels = try JSONDecoder().decode([Hotel].self, from: data)
                completion(.success(hotels))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    func fetchRooms(for hotelId: String, completion: @escaping (Result<[RoomType], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/roomtypes//hotel/\(hotelId)") else {
            print(" Invalid room URL")
            return
        }
        print("Fetching rooms from \(url)")

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                        completion(.failure(NSError(domain: "NoData", code: 0)))
                        return
                    }

            do {
                let rooms = try JSONDecoder().decode([RoomType].self, from: data)
                completion(.success(rooms))
            } catch {
                print(" Decoding error:", error)
                            if let jsonString = String(data: data, encoding: .utf8) {
                                print(" Raw JSON:", jsonString)
                            }
                            completion(.failure(error))
            }
        }.resume()
    }

    
    func createBooking(hotelId: String,
                       roomId: String,
                       checkInDate: Date,
                       checkOutDate: Date,
                       totalPrice: Double,
                       completion: @escaping (Result<Booking, Error>) -> Void) {
        
        guard let url = URL(string: "\(baseURL)/bookings") else {
            print("Invalid booking URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Retrieve userId from Keychain if you stored it at login
        guard let userId = KeychainHelper.shared.getUserId() else {
            print("No user ID found in Keychain")
            return
        }
        
        // Create request body
        let body: [String: Any] = [
            "userId": userId,
            "hotelId": hotelId,
            "roomId": roomId,
            "checkIn": ISO8601DateFormatter().string(from: checkInDate),
            "checkOut": ISO8601DateFormatter().string(from: checkOutDate),
            "totalPrice": totalPrice
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                        print(" Booking API Status:", httpResponse.statusCode)
                    }
                    
            
            guard let data = data else {
                completion(.failure(NSError(domain: "NoData", code: -1)))
                return
            }
            
            do {
                struct BookingResponse: Codable {
                    let message: String
                    let booking: Booking
                }
                let decoder = JSONDecoder()
                    decoder.dateDecodingStrategy = .iso8601

                let decoded = try decoder.decode(BookingResponse.self, from: data)
                print(" Booking decoded successfully:", decoded.booking)
                completion(.success(decoded.booking))
            } catch {
                print(" Booking decode failed:", error)
                if let raw = String(data: data, encoding: .utf8) {
                    print(" Raw response:", raw)
                }
                completion(.failure(error))
            }
        }.resume()
    }

    
    
    func fetchUserBookings(completion: @escaping (Result<[Booking], Error>) -> Void) {
        let userId = UserDefaults.standard.string(forKey: "userId") ?? ""
        guard let url = URL(string: "\(baseURL)/bookings/user/\(userId)") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = KeychainHelper.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            guard let data = data else { return }
            
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let bookings = try decoder.decode([Booking].self, from: data)
                DispatchQueue.main.async { completion(.success(bookings)) }
            } catch {
                if let raw = String(data: data, encoding: .utf8) {
                    print("Raw user bookings response:", raw)
                }
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
    
   
    func fetchUserProfile(userId: String, token: String, completion: @escaping (Result<User, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/user/\(userId)") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            do {
                let user = try JSONDecoder().decode(User.self, from: data)
                completion(.success(user))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    
    func updateUserProfile(
        userId: String,
        token: String,
        updates: [String: Any],
        completion: @escaping (Result<User, Error>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/user/\(userId)") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try? JSONSerialization.data(withJSONObject: updates)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            do {
                let responseJSON = try JSONDecoder().decode([String: User].self, from: data)
                if let user = responseJSON["user"] {
                    completion(.success(user))
                } else {
                    completion(.failure(
                        NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response from server."])
                    ))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
