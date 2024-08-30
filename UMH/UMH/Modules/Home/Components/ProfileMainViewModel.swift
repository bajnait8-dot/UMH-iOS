//
//  ProfileMainViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/04/24.
//

import Alamofire
import Foundation

class ProfileMainViewModel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    
    // MARK: - To-do check develop this method to update user data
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

extension ProfileMainViewModel {
    final func getAndUpdateUserData(completion: @escaping (Error?) -> Void) {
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
            networkManager.genericRequestToEndpoint(endpoint: .me, method: .POST, headers: headers, body: bodyData, modelResponseType: MeInfoResponse.self, success: { success in
                self.credentialManager.userName = success.data?.first?.name
                self.credentialManager.userEmail = success.data?.first?.email
                self.credentialManager.userPhone = success.data?.first?.phone
                self.credentialManager.socialSecurityNumber = success.data?.first?.socialSecurityNumber
                self.credentialManager.state = success.data?.first?.state
                if let photoURLString = success.data?.first?.photoURL, !photoURLString.isEmpty, let photoURL = URL(string: photoURLString) {
                    self.downloadImage(with: photoURL) { image, error in
                        if let image = image {
                            self.credentialManager.userProfileImage = image
                        }
                        completion(error)
                    }
                } else {
                    self.credentialManager.userProfileImage = nil
                    completion(nil)
                }
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    private func downloadImage(with url: URL, completion: @escaping (UIImage?, Error?) -> Void) {
        AF.request(url).responseData { response in
            switch response.result {
            case .success(let data):
                if let image = UIImage(data: data) {
                    completion(image, nil)
                } else {
                    completion(nil, NSError(domain: "life.unlockmyheart.ios", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to convert data to image"]))
                }
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
    
    final func updatePersonalUserData(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 402, userInfo: [NSLocalizedDescriptionKey: "Bearer token not found"]))
            return
        }
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 404, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber: CredentialManager.shared.socialSecurityNumber ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state: CredentialManager.shared.state ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL: CredentialManager.shared.profilePhotoURL ?? ""
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .updateProfileData, method: .PATCH, headers: headers, body: bodyData, modelResponseType: MeInfoResponse.self, success: { success in
                self.credentialManager.userName = success.data?.first?.name
                self.credentialManager.userEmail = success.data?.first?.email
                self.credentialManager.userPhone = success.data?.first?.phone
                self.credentialManager.socialSecurityNumber = success.data?.first?.socialSecurityNumber
                self.credentialManager.state = success.data?.first?.state
                if let photoURLString = success.data?.first?.photoURL, !photoURLString.isEmpty, let photoURL = URL(string: photoURLString) {
                    self.downloadImage(with: photoURL) { image, error in
                        if let image = image {
                            self.credentialManager.userProfileImage = image
                        }
                        completion(error)
                    }
                } else {
                    self.credentialManager.userProfileImage = nil
                    completion(nil)
                }
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

extension ProfileMainViewModel {
    final func updateOwnPIN(pin: String, completion: @escaping (Error?) -> Void) {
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
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pin: pin
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .updateProfileData, method: .PATCH, headers: headers, body: bodyData, modelResponseType: GenericModelMessageResponse.self, success: { success in
                self.credentialManager.offlinePIN = pin
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: - MSLegacy
extension ProfileMainViewModel {
    final func addNewLegacyContact(legacyFullName: String, legacyEmail: String, legacyPIN: String, legacyPhone: String, completion: @escaping (Error?) -> Void) {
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
            Constants.APIEnvironment.Legacy.legacyCollection: [
                [
                    Constants.APIEnvironment.Legacy.legacyFullName: legacyFullName,
                    Constants.APIEnvironment.Legacy.legacyEmail: legacyEmail,
                    Constants.APIEnvironment.Legacy.legacyPhone: legacyPhone,
                    Constants.APIEnvironment.Legacy.legacyPIN: legacyPIN
                ]
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .registerNewLegacyContact, method: .POST, headers: headers, body: bodyData, modelResponseType: AddLegacyResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
