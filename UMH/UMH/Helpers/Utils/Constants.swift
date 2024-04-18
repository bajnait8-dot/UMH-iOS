//
//  Constants.swift
//  UMH
//
//  Created by Daniel Vázquez on 07/02/24.
//

import Foundation

struct Constants {
    
    struct APIEnvironment {
        
        static let endpoint = "https://umhbackend-bbmk4te2qa-uw.a.run.app/"
        
        struct Secrets {
            static let clientID = "HHMUMHxssUserDotNet"
            static let secretKey = "NySO/xhND6Z+eNrQEdrByhnf3uG20z4QAJzYfdAtF5afI2+Uvgy18+3wRp67/E5h"
            static let oocpmSubscriptionKey = "86A5A3BB5EC4A4A6B7CFC5FA414C8"
        }
        
        struct APIValuesHeaders {
            static let autorization = "Authorization"
            static let headerOCPMSubscriptionKey = "Ocp-Apim-Subscription-Key"
            static let contentType = "Content-Type"
            static let applicationJSON = "application/json"
        }
    }
    
    struct PrivacyAndContactURL {
        static let privacyURL = "https://www.google.com/"
        static let contactURL = "https://www.google.com/"
    }
    
    struct UserDefaultsKeys {
        
        static let languageSwitcherShow = "LanguageSwitcherShown"
        static let appRestartedManually = "appWasRestartedManually"
        static let bearerToken = "BearerToken"
        
        struct TemporarySignUpUpKeys {
            static let signUpEmail = "SignUpEmail"
        }
    }
    
    struct CoreDataKeys {
        static let offlineEntityName = "OfflineUserData"
    }
    
    struct FirestoreKeys {
        // Main collection
        static let mobileUser = "mobile_user"
        
        // Collection to register user's data from API
        static let mobileUserAPI = "mobile_user_api_data"
        
        // Secondary Collection
        static let emails = "emails"
        
        // SignUP Data
        static let name = "fullName"
        static let mail = "email"
        static let password = "password"
        static let phoneNumber = "phoneNumber"
        static let offlinePin = "offlinePIN"
        
        static let fcmToken = "fcmToken"
        static let mobilePlatform = "iOS"
    }
    
    struct KeyChainKeys {
        static let offlinePinServiceAuth = "life.unlockmyheart.ios.pinsecurity"
    }
}
