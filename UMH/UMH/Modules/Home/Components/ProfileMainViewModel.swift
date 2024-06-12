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
    
    // MARK: - To-do check developt this method to update user data
    func updateDataOnUserDefaultsAndFirestore() {
        guard let firebaseUID = firebaseManager.auth.currentUser?.uid else { return }
        guard let currentEmail = credentialManager.userEmail,
              let currentName = CredentialManager.shared.userName,
              let currentPhoneNumber = CredentialManager.shared.userPhone,
              let currentInsurancePolicy = CredentialManager.shared.insurancePolicy,
              let currentWill = CredentialManager.shared.userHasWill else {
            return
        }
        
        var dataToUpdate: [String: Any] = [:]
        
        dataToUpdate = [Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: currentEmail, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: currentName, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone: currentPhoneNumber, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy: currentInsurancePolicy, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will: currentWill]
        
        firebaseManager.updateMobileUser(uid: firebaseUID, newData: dataToUpdate, completion: { success, error in
            if success {
                // Manage success
            } else if let error = error {
                print(error.localizedDescription)
            }
        })
    }
    
    final func fetchStates(completion: @escaping ([String]?, Error?) -> Void) {
        firebaseManager.fetchStatesForSignUp { result, error in
            if let error = error {
                completion(nil, error)
                return
            }
            
            if let statesModel = result {
                completion(statesModel.unitedStates, nil)
            } else {
                completion(nil, NSError(domain: "Data Error", code: 507, userInfo: [NSLocalizedDescriptionKey: "No states found"]))
            }
        }
    }
}
