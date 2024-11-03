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
            static let authorization = "Authorization"
            static let headerOCPMSubscriptionKey = "Ocp-Apim-Subscription-Key"
            static let contentType = "Content-Type"
            static let applicationJSON = "application/json"
        }
        
        struct AddFamilyMembersInformation {
            static let membersCollection = "Member"
            static let email = "email"
            static let name = "name"
            static let relationShip = "relationship"
            static let phone = "phone"
            static let parentOf = "parentOf"
            static let childOf = "childOf"
            
            // Is necesary to update data
            static let memberID = "memberID"
            static let newInformation = "NewInformation"
            
            // Additional values for family tree
            static let id = "id"
            static let gender = "gender"
            static let description = "description"
            static let osisRef = "osisRef"
            static let birthYear = "birthYear"
            static let deathYear = "deathYear"
            static let birthPlaceID = "birthPlaceID"
            static let deathPlaceID = "deathPlaceID"
            static let alsoCalled = "alsoCalled"
            static let writerOf = "writerOf"
            static let partnerOf = "partnerOf"
            static let knows = "knows"
            static let dateAdded = "dateAdded"
            static let imageUrl = "imageUrl"
        }
        
        struct ContactInformation {
            static let contactCollection = "Contact"
            static let contactID = "contactID"
            static let newInformation = "NewInformation"
            
            // Contact information
            static let contactName = "contactName"
            static let contactPhone = "contactPhone"
            static let contactEmail = "contactEmail"
            static let contactAddress = "contactAddress"
            static let contactType = "contactType"
        }
        
        struct Cards {
            static let newInformation = "NewInformation"
            static let cardCollection = "Card"
            static let cardID = "cardID"
            static let cardFamiliar = "cardFamiliar"
            static let cardFileURL = "cardFileURL"
            static let cardMessage = "cardMessage"
            static let cardTitle = "cardTitle"
        }
        
        struct Gifts {
            static let giftCollection = "Gift"
            static let newInfomration = "NewInformation"
            static let giftID = "giftID"
            
            static let lovedPersonToGift = "lovedPersonToGift"
            static let giftType = "giftType"
            static let giftToReason = "giftToReason"
            static let giftAccomplished = "giftAccomplished"
            static let giftDescription = "giftDescription"
            static let giftLinkURL = "giftLinkURL"
            static let giftFileURL = "giftFileURL"
        }
        
        struct Favorites {
            static let favoriteCollection = "Favorite"
            static let newInfomration = "NewInformation"
            static let favoriteID = "favoriteID"
            
            static let favoriteTitle = "favoriteTitle"
            static let favoriteType = "favoriteType"
            static let favoriteCategory = "favoriteCategory"
            static let favoriteNote = "favoriteNote"
            static let favoriteURL = "favoriteURL"
        }
        
        struct Notes {
            static let noteCollection = "Note"
            static let newInformation = "NewInformation"
            static let noteID = "noteID"
            static let noteTitle = "noteTitle"
            static let noteDescription = "noteDescription"
            static let noteFileURL = "noteFileURL"
        }
        
        struct Legacy {
            static let legacyCollection = "Legacy"
            static let newInformation = "NewInformation"
            static let legacyID = "legacyID"
            static let legacyFullName = "legacyFullName"
            static let legacyEmail = "legacyEmail"
            static let legacyBirthDay = "legacyBirthDay"
            static let legacyPhone = "legacyPhone"
            static let legacyPIN = "legacyPIN"
        }
        
        struct Tasks {
            static let newInformation = "NewInformation"
            static let taskCollection = "Task"
            static let taskID = "taskID"
            static let taskCompleted = "taskCompleted"
            static let taskName = "taskName"
            static let taskDescription = "taskDescription"
            static let taskFileURL = "taskFileURL"
            static let taskDoneFileURL = "taskDoneFileURL"
        }
        
        struct Distributions {
            static let newInformation = "NewInformation"
            static let distributionCollection = "Distribution"
            static let distributionID = "distributionID"
            
            static let distributionTo = "distributionTo"
            static let distributionAmmount = "distributionAmmount"
            static let distributionReason = "distributionReason"
            static let distributionRelationShip = "distributionRelationShip"
        }
        
        struct FirebaseStorage {
            static let localizablesURL = "gs://umhbackend.appspot.com/Localizable.json"
        }
    }
    
    struct PrivacyAndContactURL {
        static let privacyURL = "https://www.facebook.com/"
        static let contactURL = "https://www.twitter.com/"
    }
    
    struct UserDefaultsKeys {
        
        static let languageSwitcherShow = "LanguageSwitcherShown"
        static let appRestartedManually = "appWasRestartedManually"
        static let bearerToken = "BearerToken"
        static let firstTime = "FirstTimeUser"
        static let selectedLanguage = "SelectedLanguageCode"
        static let firebaseUID = "firebaseUID"
        static let uidGeneratedByAPI = "uidGeneratedByAPI"
        static let userCompletesTheirProfile = "userCompletesTheirProfile"
        
        struct FamilyTree {
            static let jsonURL = "jsonURL"
            static let userID = "id"
        }
        
        struct TemporarySignUpUpKeys {
            static let signUpEmail = "SignUpEmail"
        }
        
        struct UserDefaultsDataStorageKeys {
            // User Information
            static let name = "name"
            static let email = "email"
            static let password = "password"
            static let phone = "phone"
            static let socialSecurityNumber = "socialSecurityNumber"
            static let state = "state"
            static let insurancePolicy = "insurancePolicy"
            static let will = "will"
            static let birthDay = "birthDay"
            static let pushApn = "pushTokenAPN"
            static let mobileiOSPlatformValue = "iOS"
            static let platform = "platform"
            static let generatedByApi = "generatedByApi"
            static let isBiometricActive = "isBiometricActive"
            static let photoURL = "photoURL"
            static let uid = "uid"
            static let userProfileImage = "userProfileImage"
            static let pin = "pin"
            
            // User configuration
            static let userComesFromSignUp = "userComesFromSignUp"
            
            // Offline mode
            static let userComesFromOfflineMode = "userComesFromOfflineMode"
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
        static let configurationValues = "configuration_values"
        
        struct CardsTypes {
            static let collectionName = "CardsTypes"
            static let cardsTypesListEN = "CardsTypesListEN"
            static let cardsTypesListES = "CardsTypesListES"
        }
        
        struct CategoryType {
            static let collectionName = "CategoryType"
            static let categoryTypeEn = "CategoryTypeEn"
            static let categoryTypeEs = "categoryTypeEs"
        }
        
        struct Links {
            static let linksCollection = "Links"
            static let privacyURL = "PrivacyURL"
            static let termsAndConditionsURL = "TermsAndConditionsURL"
        }
        
        struct States {
            static let statesDocument = "States"
            static let unitedStatesData = "unitedStates"
        }
        
        enum LanguageCodeField {
            static let languageCodeBody = "languageCode"
        }

        // MARK: - Cards subcollections
        struct CardsCollection {
            // Main collection title
            static let cards = "Cards"
            
            // Database fields
            static let title = "Title"
            static let message = "Message"
            static let fileURL = "FileURL"
            static let dateAdded = "DateAdded"
            static let destination = "Destination"
            static let cardType = "CardType"
        }
        
        // MARK: - Loved person records
        struct LovedPersonCollection {
            static let lovedPersonCollection = "LovedPerson"
            
            // Data
            static let lovedPersonEmail = "EmailLovedPerson"
            static let lovedPersonName = "LovedPersonName"
            static let lovedPersonPhone = "LovedPersonContactNumber"
            static let lovedPersonRelationShip = "Relationship"
        }
        
        // MARK: - Destinations
        struct DestinationsCollection {
            static let destinations = "Destinations"
            static let destinationsNames = "DestinationsNames"
        }
        
        // MARK: - Firestore Storage values
        struct FirestoreStorageKeys {
            static let profilePictures = "ProfilePictures"
            static let giftsPictures = "GiftsPictures"
        }
        
        struct Buckets {
            static let savedImagesBucket = "SavedImages"
        }
    }
    
    struct KeyChainKeys {
        static let offlinePinServiceAuth = "life.unlockmyheart.ios.pinsecurity"
    }
}
