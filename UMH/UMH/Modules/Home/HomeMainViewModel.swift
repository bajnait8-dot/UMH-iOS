//
//  HomeMainViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/04/24.
//

import Foundation

class HomeMainViewModel {
    
    private let networkManager = NetworkManager.shared
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    let credentialManager = CredentialManager.shared
    
    func getAndUpdateUserData(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 401, userInfo: [NSLocalizedDescriptionKey: "Bearer token not found"]))
            return
        }
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.autorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            "uid": currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .me, method: .POST, headers: headers, body: bodyData, modelResponseType: MeInfoResponse.self, success: { success in
                self.credentialManager.userName = success.data.first?.name
                self.credentialManager.userEmail = success.data.first?.email
                self.credentialManager.userPhone = success.data.first?.phone
                self.credentialManager.insurancePolicy = success.data.first?.insurancePolicy
                self.credentialManager.userHasWill = success.data.first?.will
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
