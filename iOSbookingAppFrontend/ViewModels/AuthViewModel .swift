//
//  AuthViewModel.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-18.
//

import Foundation
import LocalAuthentication

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var name = ""
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var isLoggedIn = false

    func signup() {
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }
        isLoading = true
        APIService.shared.signup(name: name, email: email, password: password) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success:
                    self.errorMessage = "Signup successful! Please log in."
                case .failure(let error):
                    self.errorMessage = "Signup failed: \(error.localizedDescription)"
                }
            }
        }
    }

    func login() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Enter email and password"
            return
        }
        
        isLoading = true
        
        APIService.shared.login(email: email, password: password) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                
                switch result {
                            case .success(let response):
                                KeychainHelper.shared.saveToken(response.token)
                                KeychainHelper.shared.saveUserId(response.user.id)
                    
                        KeychainHelper.shared.saveUserName(response.user.name)
                        KeychainHelper.shared.saveUserEmail(response.user.email)

                                BookingViewModel.clearLocalCache() // delete old user's data

                                self.isLoggedIn = true
                    print(" Login success.")
                                   print("👤 User ID:", response.user.id)
                                   print("👤 Name:", response.user.name)
                                   print("📧 Email:", response.user.email)

                            case .failure(let error):
                                self.errorMessage = "Login failed: \(error.localizedDescription)"
                            }
                        }
                    }
                }

    func tryAutoLoginWithFaceID() {
        guard KeychainHelper.shared.getToken() != nil else {
            errorMessage = "No saved session found."
            return
        }

        let context = LAContext()
        var err: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                   localizedReason: "Authenticate to log in") { success, _ in
                DispatchQueue.main.async {
                    if success {
                        print(" Face ID success.")
                        self.isLoggedIn = true
                    } else {
                        self.errorMessage = "Face ID failed."
                    }
                }
            }
        } else {
            errorMessage = "Face ID not available."
        }
    }
}
