//
//  CredentialManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/04/24.
//

import Foundation

open class CredentialManager {
    
    public static let shared: CredentialManager = CredentialManager()
    
    open var userName: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.name) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.name)
        }
    }
    
    open var userEmail: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.email) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.email)
        }
    }
    
    open var userPassword: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.password) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.password)
        }
    }
    
    open var userPhone: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.phoneNumber) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.phoneNumber)
        }
    }
    
    open var offlinePinAccess: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.offlinePINAccess) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.UserDefaultsKeys.UserDataDefaultsKeys.offlinePINAccess)
        }
    }
    
    open var pushTokenAPN: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.FirestoreKeys.fcmToken) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.FirestoreKeys.fcmToken)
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
            return UserDefaults.standard.object(forKey: Constants.FirestoreKeys.insurancePolicy) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.FirestoreKeys.insurancePolicy)
        }
    }
    
    open var userHasWill: String? {
        get {
            return UserDefaults.standard.object(forKey: Constants.FirestoreKeys.will) as? String
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Constants.FirestoreKeys.will)
        }
    }
}
