//
//  RecordMemberViewmodel.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/04/24.
//

import Foundation

final class RecordMemberViewmodel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    var userInformation: UserInformationModelResponse?
    var destinationsModel: DestinationsModel?
    var cardsTypesModel: CardsTypesModel?
    var recordsMemberModel: RecordMemberModel?
    
    final func addFamilyMember(email: String, name: String, phone: String, relationship: String, completion: @escaping (Error?) -> Void) {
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
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection: [
                [
                    Constants.APIEnvironment.AddFamilyMembersInformation.email: email,
                    Constants.APIEnvironment.AddFamilyMembersInformation.name: name,
                    Constants.APIEnvironment.AddFamilyMembersInformation.phone: phone,
                    Constants.APIEnvironment.AddFamilyMembersInformation.relationShip: relationship
                ]
            ]
        ]
        
        // API request
        do {
            var bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            if var jsonObject = try JSONSerialization.jsonObject(with: bodyData, options: []) as? [String: Any] {
                if let members = jsonObject.removeValue(forKey: Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection) {
                    jsonObject[Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection] = members
                }
                bodyData = try JSONSerialization.data(withJSONObject: jsonObject)
            }
            networkManager.genericRequestToEndpoint(endpoint: .addFamilyMember, method: .POST, headers: headers, body: bodyData, modelResponseType: AddFamilyMemberResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
