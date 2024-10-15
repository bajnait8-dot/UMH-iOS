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
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userEmail: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userPassword: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userPhone: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var socialSecurityNumber: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var birthDay: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var isBiometricsEnabled: Bool? {
        get {
            return UserDefaults.standard.bool(forKey: Constants.MobileKeys.userEnabledBiometrics)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.MobileKeys.userEnabledBiometrics)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var insurancePolicy: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userHasWill: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var state: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var profilePhotoURL: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL) as? String
        }
        set {
            UserDefaults.standard.setValue(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var offlinePIN: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pin) as? String
        }
        set {
            UserDefaults.standard.setValue(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pin)
            UserDefaults.standard.synchronize()
        }
    }
    
    // MARK: - User Default's configuration values
    open var pushTokenAPN: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userComesFromSignUp: Bool? {
        get {
            return UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromSignUp)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromSignUp)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userComesFromOfflineMode: Bool? {
        get {
            return UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromOfflineMode)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromOfflineMode)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var bearerToken: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.bearerToken) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.bearerToken)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var uidGeneratedByFirebase: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.firebaseUID) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.firebaseUID)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var languageSelected: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.selectedLanguage) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.selectedLanguage)
            UserDefaults.standard.synchronize()
        }
    }
    
    // Used by family tree
    open var idGeneratedToUseOnfamilyTree: Int? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.FamilyTree.userID) as? Int
        }
        set {
            UserDefaults.standard.setValue(newValue, forKey: Constants.UserDefaultsKeys.FamilyTree.userID)
            UserDefaults.standard.synchronize()
        }
    }
    
    // Saves the URL of the JSON used by the Family Tree
    open var familyTreeJSONURL: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.FamilyTree.jsonURL) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.FamilyTree.jsonURL)
            UserDefaults.standard.synchronize()
        }
    }
    
    open var userCompletesTheirProfile: Bool? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.userCompletesTheirProfile) as? Bool
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.userCompletesTheirProfile)
            UserDefaults.standard.synchronize()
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
                UserDefaults.standard.synchronize()
            } else {
                UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userProfileImage)
                UserDefaults.standard.synchronize()
            }
        }
    }
}

// MARK: This sign out the user
extension CredentialManager {
    public func signOut() {
        let keys = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay,
            Constants.MobileKeys.userEnabledBiometrics,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pin,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userComesFromSignUp,
            Constants.UserDefaultsKeys.bearerToken,
            Constants.UserDefaultsKeys.firebaseUID,
            Constants.UserDefaultsKeys.userCompletesTheirProfile,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.userProfileImage
        ]
        
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
        }
        
        UserDefaults.standard.synchronize()
    }
}
