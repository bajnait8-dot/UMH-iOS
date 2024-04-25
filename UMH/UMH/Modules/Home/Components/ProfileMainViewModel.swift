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
            networkManager.genericRequestToEndpoint(urlString: "api/searchByUID", method: "POST", headers: headers, body: bodyData, modelResponseType: UserInformationModelResponse.self, success: { success in
                self.credentialManager.userName = success.name
                self.credentialManager.userEmail = success.email
                self.credentialManager.userPhone = success.phoneNumber
                self.credentialManager.insurancePolicy = success.insurancePolicy
                self.credentialManager.userHasWill = success.will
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
        
        dataToUpdate = [Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: currentEmail, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: currentName, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phoneNumber: currentPhoneNumber, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy: currentInsurancePolicy, Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will: currentWill]
        
        firebaseManager.updateMobileUser(uid: firebaseUID, newData: dataToUpdate, completion: { success, error in
            if success {
                // Manage success
            } else if let error = error {
                print(error.localizedDescription)
            }
        })
    }
    
    func updateAndFetchFirestoreData() {
        guard let uid = firebaseManager.auth.currentUser?.uid else {
            return
        }
        firebaseManager.fetchUserData(uid: uid) { userData, error in
            if let userData = userData {
                self.credentialManager.insurancePolicy = userData.insurancePolicy
                self.credentialManager.userHasWill = userData.will
                self.credentialManager.userName = userData.name
                self.credentialManager.userEmail = userData.email
                self.credentialManager.userPhone = userData.phoneNumber
            } else if let error = error {
                print("Error al obtener los datos del usuario de Firebase: \(error)")
            }
        }
    }
}
