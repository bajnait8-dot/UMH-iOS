//
//  InformationListGenericViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 13/06/24.
//

import Alamofire
import Foundation

final class InformationListGenericViewModel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    
    // Models
    var familyMembers: [FamilyMembersResponseData] = []
    
}

extension InformationListGenericViewModel {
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
    
    final func deleteFamiliar(memberID: String, completion: @escaping (Error?) -> Void) {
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
            Constants.APIEnvironment.AddFamilyMembersInformation.memberID: memberID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .deleteFamilyMember, method: .DELETE, headers: headers, body: bodyData, modelResponseType: GenericModelMessageResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func updateFamiliar(memberID: String, fullName: String, phone: String, mail: String, relationship: String, completion: @escaping (Error?) -> Void) {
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
            Constants.APIEnvironment.AddFamilyMembersInformation.memberID: memberID,
            Constants.APIEnvironment.AddFamilyMembersInformation.newInformation: [
                Constants.APIEnvironment.AddFamilyMembersInformation.name: fullName,
                Constants.APIEnvironment.AddFamilyMembersInformation.phone: phone,
                Constants.APIEnvironment.AddFamilyMembersInformation.email: mail,
                Constants.APIEnvironment.AddFamilyMembersInformation.relationShip: relationship,
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .updateFamilyMemberInformation, method: .PATCH, headers: headers, body: bodyData, modelResponseType: GenericModelMessageResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
