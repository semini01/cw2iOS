//
//  KeychainHelper.swift
//  iOSbookingAppFrontend
//
//  Created by Semini Wickramasinghe on 2025-09-07.
//

import Foundation
import Security

class KeychainHelper {
    static let shared = KeychainHelper()
    private init() {}
    
    
    func saveToken(_ token: String) {
        save(key: "userToken", value: token)
    }
    
    
    func getToken() -> String? {
        return read(key: "userToken")
    }
    
    
    func deleteToken() {
        delete(key: "userToken")
    }
    
    
    func saveUserId(_ id: String) {
        save(key: "userId", value: id)
    }

    func getUserId() -> String? {
        return read(key: "userId")
    }
    
    func saveUserName(_ name: String) {
            save(key: "userName", value: name)
    }
    func getUserName() -> String? {
            read(key: "userName")
    }

    func deleteUserName() {
            delete(key: "userName")
    }
        
    func saveUserEmail(_ email: String) {
            save(key: "userEmail", value: email)
    }

    func getUserEmail() -> String? {
            read(key: "userEmail")
    }

    func deleteUserEmail() {
            delete(key: "userEmail")
    }

    func deleteUserId() {
        delete(key: "userId")
    }
    func logout() {
            deleteToken()
            deleteUserId()
            deleteUserName()
            deleteUserEmail()
            print(" User logged out .")
    }
        
    
//
//    private func save(key: String, value: String) {
//        guard let data = value.data(using: .utf8) else { return }
//
//        // Delete old value if it exists
//        delete(key: key)
//
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key,
//            kSecValueData as String: data
//        ]
//
//        let status = SecItemAdd(query as CFDictionary, nil)
//        if status == errSecSuccess {
//            print(" Keychain saved successfully for key: \(key)")
//        } else {
//            print(" Keychain save failed with code: \(status)")
//        }
//    }
//
//    private func read(key: String) -> String? {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key,
//            kSecReturnData as String: true,
//            kSecMatchLimit as String: kSecMatchLimitOne
//        ]
//
//        var item: AnyObject?
//        let status = SecItemCopyMatching(query as CFDictionary, &item)
//
//        if status == errSecSuccess, let data = item as? Data,
//           let value = String(data: data, encoding: .utf8) {
//            return value
//        } else {
//            print(" No keychain item found for key: \(key)")
//            return nil
//        }
//    }
//
//    private func delete(key: String) {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key
//        ]
//        SecItemDelete(query as CFDictionary)
//    }
    
    private func save(key: String, value: String) {
           if let data = value.data(using: .utf8) {
               delete(key: key)
               
               let query: [String: Any] = [
                   kSecClass as String: kSecClassGenericPassword,
                   kSecAttrAccount as String: key,
                   kSecValueData as String: data
               ]
               SecItemAdd(query as CFDictionary, nil)
           }
       }

       private func read(key: String) -> String? {
           let query: [String: Any] = [
               kSecClass as String: kSecClassGenericPassword,
               kSecAttrAccount as String: key,
               kSecReturnData as String: true,
               kSecMatchLimit as String: kSecMatchLimitOne
           ]
           
           var item: AnyObject?
           if SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess {
               if let data = item as? Data {
                   return String(data: data, encoding: .utf8)
               }
           }
           return nil
       }

       private func delete(key: String) {
           let query: [String: Any] = [
               kSecClass as String : kSecClassGenericPassword,
               kSecAttrAccount as String : key
           ]
           SecItemDelete(query as CFDictionary)
       }
    
    
}
