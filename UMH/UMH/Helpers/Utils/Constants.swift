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
        static let firstTime = "FirstTimeUser"
        
        struct TemporarySignUpUpKeys {
            static let signUpEmail = "SignUpEmail"
        }
        
        struct UserDefaultsDataStorageKeys {
            // User Information
            static let name = "name"
            static let email = "email"
            static let password = "password"
            static let phoneNumber = "phoneNumber"
            static let offlinePINAccess = "offlinePINAccess"
            static let insurancePolicy = "insurancePolicy"
            static let will = "will"
            static let birthDay = "birthDay"
            static let pushApn = "pushTokenAPN"
            static let mobileiOSPlatformValue = "iOS"
            static let platform = "platform"
            static let generatedByApi = "generatedByApi"
            
            // User configuration
            static let userComesFromSignUp = "userComesFromSignUp"
        }
    }
    
    struct CoreDataKeys {
        static let offlineEntityName = "OfflineUserData"
    }
    
    struct MobileKeys {
        static let userEnabledBiometrics = "userEnabledBiometrics"
    }
    
    struct FirestoreKeys {
        // Main collections
        static let mobileUser = "mobile_user"
        static let emails = "emails"
        
        // MARK: - Cards subcollections
        struct CardsCollection {
            static let cards = "Cards"
        }
        
        // MARK: - Cards Types
        struct CardsTypesCollection {
            static let cardsTypesMainCollection = "CardsTypes"
            static let cardsTypesLists = "CardsTypesList"
        }
        
        // MARK: - Destinations
        struct DestinationsCollection {
            static let destinations = "Destinations"
            static let destinationsNames = "DestinationsNames"
        }
        
        // MARK: - Firestore Storage values
        struct FirestoreStorageKeys {
            static let profilePictures = "ProfilePictures"
        }
    }
    
    struct KeyChainKeys {
        static let offlinePinServiceAuth = "life.unlockmyheart.ios.pinsecurity"
    }
}
