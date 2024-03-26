//
//  Constants.swift
//  UMH
//
//  Created by Daniel Vázquez on 07/02/24.
//

import Foundation

struct Constants {
    
    struct PrivacyAndContactURL {
        static let privacyURL = "https://www.google.com/"
    }
    
    struct UserDefaultsKeys {
        
        static let languageSwitcherShow = "LanguageSwitcherShown"
        static let appRestartedManually = "appWasRestartedManually"
        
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
        
        // SignUP Data
        static let name = "fullName"
        static let mail = "email"
        static let password = "password"
        static let phoneNumber = "phoneNumber"
        static let offlinePin = "offlinePIN"
    }
    
    struct KeyChainKeys {
        static let offlinePinServiceAuth = "life.unlockmyheart.ios.pinsecurity"
    }
}
