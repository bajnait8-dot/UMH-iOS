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
    
    // MARK: - To-do check developt this method to update user data
    func updateDataOnUserDefaultsAndFirestore(data: UserInformationModelResponse?) {
        guard let uid = firebaseManager.auth.currentUser?.uid else { return }
        guard let currentPassword = credentialManager.userPassword else { return }
        
    }
    
    func updateFirestoreData() {
        guard let uid = firebaseManager.auth.currentUser?.uid else {
            return
        }
        
        guard let currentPassword = credentialManager.userPassword,
              let currentOfflinePin = credentialManager.offlinePinAccess,
              let currentEmail = credentialManager.userEmail,
              let currentPushTokenAPN = CredentialManager.shared.pushTokenAPN,
              let currentName = CredentialManager.shared.userName,
              let currentPhoneNumber = CredentialManager.shared.userPhone,
              let currentInsurancePolicy = CredentialManager.shared.insurancePolicy,
              let currentWill = CredentialManager.shared.userHasWill else {
            return
        }
        
        var updatedData: [String: Any] = [:]
        if currentPassword != self.credentialManager.userPassword {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password] = currentPassword
        }
        if currentOfflinePin != self.credentialManager.offlinePinAccess {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.offlinePINAccess] = currentOfflinePin
        }
        if currentEmail != self.credentialManager.userEmail {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email] = currentEmail
        }
        if currentPushTokenAPN != CredentialManager.shared.pushTokenAPN {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn] = currentPushTokenAPN
        }
        if currentName != CredentialManager.shared.userName {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email] = currentName
        }
        if currentPhoneNumber != CredentialManager.shared.userPhone {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phoneNumber] = currentPhoneNumber
        }
        if currentInsurancePolicy != CredentialManager.shared.insurancePolicy {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.insurancePolicy] = currentInsurancePolicy
        }
        if currentWill != CredentialManager.shared.userHasWill {
            updatedData[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.will] = currentWill
        }
        
        if !updatedData.isEmpty {
            firebaseManager.updateMobileUser(uid: uid, newData: updatedData, completion: { result, error in
                if result {
                    self.credentialManager.insurancePolicy = currentInsurancePolicy
                    self.credentialManager.userHasWill = currentWill
                    self.credentialManager.userName = currentName
                    self.credentialManager.userEmail = currentEmail
                    self.credentialManager.userPhone = currentPhoneNumber
                }
                if let error = error {
                    print("Error actualizando los datos: \(error)")
                }
            })
        }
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
