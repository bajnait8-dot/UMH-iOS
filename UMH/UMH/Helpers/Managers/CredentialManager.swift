//
//  CredentialManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/04/24.
//

import UIKit
import Foundation

open class CredentialManager {
    
    public static let shared: CredentialManager = CredentialManager()
    
    // MARK: - User information
    open var userName: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name)
        }
    }
    
    open var userEmail: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email)
        }
    }
    
    open var userPassword: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password)
        }
    }
    
    open var userPhone: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone)
        }
    }
    
    open var socialSecurityNumber: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber)
        }
    }
    
    open var birthDay: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay)
        }
    }
    
    open var isBiometricsEnabled: Bool? {
        get {
            return UserDefaults.standard.bool(forKey: Constants.MobileKeys.userEnabledBiometrics)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.MobileKeys.userEnabledBiometrics)
        }
    }
    
    open var insurancePolicy: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy)
        }
    }
    
    open var userHasWill: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will)
        }
    }
    
    open var state: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state)
        }
    }
    
    open var profilePhotoURL: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL) as? String
        }
        set {
            UserDefaults.standard.setValue(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL)
        }
    }
    
    // MARK: - User Default's configuration values
    open var pushTokenAPN: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn)
        }
    }
    
    open var userComesFromSignUp: Bool? {
        get {
            return UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromSignUp)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromSignUp)
        }
    }
    
    open var bearerToken: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.bearerToken) as? String
        }
        set {
            UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.bearerToken)
        }
    }
    
    open var uidGeneratedByFirebase: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.firebaseUID) as? String
        }
        set {
            UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.firebaseUID)
        }
    }
    
    open var userCompletesTheirProfile: Bool? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.userCompletesTheirProfile) as? Bool
        }
        set {
            UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.userCompletesTheirProfile)
        }
    }
    
    open var userProfileImage: UIImage? {
        get {
            if let imageData = UserDefaults.standard.data(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userProfileImage) {
                return UIImage(data: imageData)
            }
            return nil
        }
        set {
            if let newValue = newValue, let imageData = newValue.pngData() {
                UserDefaults.standard.set(imageData, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userProfileImage)
            } else {
                UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userProfileImage)
            }
        }
    }
}
