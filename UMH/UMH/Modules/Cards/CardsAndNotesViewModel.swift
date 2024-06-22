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
    
    // Models
    var familyMembers: [FamilyMembersResponseData] = []
    var familyMembersNames: [String] {
        return familyMembers.compactMap { $0.name }
    }
    
}

// MARK: - Add new card methods
extension CardsAndNotesViewModel {
    final func getFamiliarInformation(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.autorization: "\(bearerToken)",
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
            Constants.APIEnvironment.APIValuesHeaders.autorization: bearerToken,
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
            networkManager.genericRequestToEndpoint(endpoint: .registerCard, method: .POST, headers: headers, body: bodyData, modelResponseType: AddedCardResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func getAllCards(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.autorization: bearerToken,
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
            networkManager.genericRequestToEndpoint(endpoint: .getRecordedCards, method: .POST, headers: headers, body: bodyData, modelResponseType: AddedCardResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
