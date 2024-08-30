//
//  CardsAndNotesViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/04/24.
//

import UIKit
import Foundation

final class CardsAndNotesViewModel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    var userInformation: UserInformationModelResponse?
    var destinationsModel: DestinationsModel?
    var cardsTypesModel: CardsTypesModel?
    var favoritesCategory: [CategoriesResponseData] = []
    var giftsCategories: [String] = []
    
    // Models
    var familyMembers: [FamilyMembersResponseData] = []
    var familyMembersNames: [String] {
        return familyMembers.compactMap { $0.name }
    }
    
}

// MARK: - Add new card methods
/*
 * We need to call only the POST card method to create the card because I call the other methods on InformationListGenericViewModel
*/
extension CardsAndNotesViewModel {
    final func getFamiliarInformation(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .retrieveFamilyMembersInformation, method: .POST, headers: headers, body: bodyData, modelResponseType: FamilyMembersResponse.self, success: { [weak self] success in
                self?.familyMembers = success.data
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func addNewCard(cardTitle: String, cardFamiliar: String, cardFileURL: String?, cardMessage: String, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Cards.cardCollection: [
                [
                    Constants.APIEnvironment.Cards.cardFamiliar: cardFamiliar,
                    Constants.APIEnvironment.Cards.cardMessage: cardMessage,
                    Constants.APIEnvironment.Cards.cardFileURL: cardFileURL ?? "",
                    Constants.APIEnvironment.Cards.cardTitle: cardTitle
                ]
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerNewLetter, method: .POST, headers: headers, body: bodyData, modelResponseType: AddedCardResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func loadFavoritesCategory(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        let selectedLanguageCode = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.selectedLanguage)?.lowercased() ?? "en"
        
        let languageEnum: Language
        switch selectedLanguageCode {
        case "en", "en-us":
            languageEnum = .english(.us)
        case "es-mx":
            languageEnum = .spanish(.mx)
        default:
            completion(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid language code"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.FirestoreKeys.LanguageCodeField.languageCodeBody: selectedLanguageCode
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .getCategoryTypes, method: .POST, headers: headers, body: bodyData, modelResponseType: CategoriesResponse.self, success: { success in
                completion(nil)
                self.favoritesCategory = success.data ?? []
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: - GIFTS Methods here
extension CardsAndNotesViewModel {
    final func addNewGift(lovedPersonToGift: String, giftType: String, giftDescription: String, giftFileURL: String, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let giftDict: [String: Any] = [
            Constants.APIEnvironment.Gifts.lovedPersonToGift: lovedPersonToGift,
            Constants.APIEnvironment.Gifts.giftType: giftType,
            Constants.APIEnvironment.Gifts.giftDescription: giftDescription,
            Constants.APIEnvironment.Gifts.giftFileURL: giftFileURL
        ]
        
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Gifts.giftCollection: [ giftDict ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerNewGift, method: .POST, headers: headers, body: bodyData, modelResponseType: AddGiftResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func getGiftCategories(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        let selectedLanguageCode = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.selectedLanguage)?.lowercased() ?? "en"
        
        let languageEnum: Language
        switch selectedLanguageCode {
        case "en", "en-us":
            languageEnum = .english(.us)
        case "es-mx":
            languageEnum = .spanish(.mx)
        default:
            completion(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid language code"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.FirestoreKeys.LanguageCodeField.languageCodeBody: selectedLanguageCode
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .getCategoriesOfSpecialOcassions, method: .POST, headers: headers, body: bodyData, modelResponseType: RelationShipsResponse.self, success: { success in
                completion(nil)
                self.giftsCategories = success.data ?? []
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: - Favorites
extension CardsAndNotesViewModel {
    final func addNewFavorite(favoriteTitle: String, favoriteURL: String, favoriteType: String, favoriteCategory: String, favoriteNote: String, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Favorites.favoriteCollection: [
                [
                    Constants.APIEnvironment.Favorites.favoriteTitle: favoriteTitle,
                    Constants.APIEnvironment.Favorites.favoriteType: favoriteType,
                    Constants.APIEnvironment.Favorites.favoriteCategory: favoriteCategory,
                    Constants.APIEnvironment.Favorites.favoriteNote: favoriteNote,
                    Constants.APIEnvironment.Favorites.favoriteURL: favoriteURL
                ]
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerFavorite, method: .POST, headers: headers, body: bodyData, modelResponseType: AddedCardResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: - CARDS
extension CardsAndNotesViewModel {
    final func addNewNote(noteTitle: String, noteMessage: String, noteFileURL: String, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Notes.noteCollection: [
                [
                    Constants.APIEnvironment.Notes.noteTitle: noteTitle,
                    Constants.APIEnvironment.Notes.noteDescription: noteMessage,
                    Constants.APIEnvironment.Notes.noteFileURL: noteFileURL
                ]
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerNewNote, method: .POST, headers: headers, body: bodyData, modelResponseType: AddedCardResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: - Task
extension CardsAndNotesViewModel {
    final func updateTask(taskID: String, taskCompleted: Bool, taskDescription: String, taskName: String, taskFileURL: String, taskDoneFileURL: String?, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Tasks.taskID: taskID,
            Constants.APIEnvironment.Tasks.newInformation: [
                Constants.APIEnvironment.Tasks.taskName: taskName,
                Constants.APIEnvironment.Tasks.taskCompleted: taskCompleted,
                Constants.APIEnvironment.Tasks.taskDescription: taskDescription,
                Constants.APIEnvironment.Tasks.taskFileURL: taskFileURL,
                Constants.APIEnvironment.Tasks.taskDoneFileURL: taskDoneFileURL ?? ""
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .updateTask, method: .PATCH, headers: headers, body: bodyData, modelResponseType: GenericModelMessageResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func deleteTask(taskID: String, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Tasks.taskID: taskID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .deleteTask, method: .DELETE, headers: headers, body: bodyData, modelResponseType: GenericModelMessageResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func addNewTask(taskTitle: String, taskMessage: String, taskFileURL: String, taskCompleted: Bool? = false, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Tasks.taskCollection: [
                [
                    Constants.APIEnvironment.Tasks.taskName: taskTitle,
                    Constants.APIEnvironment.Tasks.taskCompleted: taskCompleted ?? false,
                    Constants.APIEnvironment.Tasks.taskDescription: taskMessage,
                    Constants.APIEnvironment.Tasks.taskFileURL: taskFileURL
                ]
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerNewTask, method: .POST, headers: headers, body: bodyData, modelResponseType: TaskGenericResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: Distributions
extension CardsAndNotesViewModel {
    final func registerDistributon(distributionTo: String, distributionAmmount: String, distributionReason: String, distributionRelationShip: String, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.Distributions.distributionCollection: [
                [
                    Constants.APIEnvironment.Distributions.distributionTo: distributionTo,
                    Constants.APIEnvironment.Distributions.distributionAmmount: distributionAmmount,
                    Constants.APIEnvironment.Distributions.distributionReason: distributionReason,
                    Constants.APIEnvironment.Distributions.distributionRelationShip: distributionRelationShip
                ]
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerNewdistribution, method: .POST, headers: headers, body: bodyData, modelResponseType: TaskGenericResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
