//
//  ProfileMainViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/04/24.
//

import Foundation

class ProfileMainViewModel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    var userInformation: UserInformationModelResponse?
    
    func getAndUpdateUserData() {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.autorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        guard let currentUID = firebaseManager.auth.currentUser?.uid else { return }
        let bodyDict: [String: Any] = [
            "uid": currentUID
        ]
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(urlString: "api/searchByUID", method: "POST", headers: headers, body: bodyData, modelResponseType: UserInformationModelResponse.self, success: { succes in
                self.credentialManager.userName = succes.name
                self.credentialManager.insurancePolicy = succes.insurancePolicy
                self.credentialManager.userEmail = succes.email
                self.credentialManager.userHasWill = succes.will
            }, failure: { error in
                
            })
        } catch {
            // Error handler
        }
    }
}
