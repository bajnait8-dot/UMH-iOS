//
//  LocalSecurityManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 20/03/24.
//

import Security
import Foundation

class LocalSecurityManager {
    
    private let service = Constants.KeyChainKeys.offlinePinServiceAuth
    private let offlinePin = Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pin
    private var savedPIN: String?
    private var savedUID: String?
    
    func savePIN(_ pin: String) -> Bool {
        let pinData = pin.data(using: .utf8)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "pin",
            kSecValueData as String: pinData ?? Data()
        ]
        
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecSuccess {
            savedPIN = pin
            return true
        } else {
            return false
        }
    }
    
    func saveUID(_ uid: String) -> Bool {
        
        let pinData = uid.data(using: .utf8)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "uid",
            kSecValueData as String: pinData ?? Data()
        ]
        
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecSuccess {
            savedUID = uid
            return true
        } else {
            return false
        }
    }
    
    func readPIN() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "pin",
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess, let pinData = result as? Data else { return nil }
        
        savedPIN = String(data: pinData, encoding: .utf8)
        return savedPIN
    }
    
    func readUID() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "uid",
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess, let pinData = result as? Data else { return nil }
        
        savedUID = String(data: pinData, encoding: .utf8)
        return savedUID
    }
    
    func verifyPIN(_ pin: String) -> Bool {
        guard let savedPIN = savedPIN else { return false }
        return pin == savedPIN
    }
    
    func deletePIN() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrService as String: offlinePin,
            kSecAttrAccount as String: "pin"
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        savedPIN = nil
        return status == errSecSuccess
    }
}
