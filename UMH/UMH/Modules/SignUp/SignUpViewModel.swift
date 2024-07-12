//
//  SignUpViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 06/02/24.
//

import Foundation

enum UserKeyModel {
    
    case email
    case phoneNumber
    case socialSecurityNumber
    case password
    case platform
    case pushTokenAPN
    case birthDay
    case name
    case state
    case isBiometricsActive
    case photoURL
    
    func key() -> String {
        switch self {
        case .email:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email
        case .phoneNumber:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone
        case .socialSecurityNumber:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber
        case .password:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password
        case .platform:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform
        case .pushTokenAPN:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn
        case .birthDay:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay
        case .name:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name
        case .state:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state
        case .isBiometricsActive:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.isBiometricActive
        case .photoURL:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL
        }
    }
}

class SignUpViewModel {
    
    private let networkManager = NetworkManager.shared
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    let credentialsManager = CredentialManager.shared
    
    final func saveDataToModelAndUserDefaults(value: String?, forKey key: UserKeyModel, completion: @escaping (Bool) -> Void) {
        guard let value = value else {
            completion(false)
            return
        }
        
        switch key {
        case .email:
            signUpModel.email = value
        case .phoneNumber:
            signUpModel.phoneNumber = value
        case .socialSecurityNumber:
            signUpModel.offlinePINAccess = Int(value)
        case .password:
            signUpModel.password = value
        case .platform:
            signUpModel.platform = Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue
        case .pushTokenAPN:
            signUpModel.pushTokenAPN = credentialsManager.pushTokenAPN
        case .birthDay:
            signUpModel.birthDay = credentialsManager.birthDay
        case .name:
            signUpModel.name = credentialsManager.userName
        case .state:
            signUpModel.state = credentialsManager.state
        case .isBiometricsActive:
            signUpModel.isBiometricActive = credentialsManager.isBiometricsEnabled
        case .photoURL:
            signUpModel.photoURL = credentialsManager.profilePhotoURL
        }
        
        UserDefaults.standard.set(value, forKey: key.key())
        completion(true)
    }
    
    // MARK: - Fetching USA's states lists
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
    
    final func registerUserOnFinalStep(completion: @escaping (Bool, Error?) -> Void) {
        guard let firebaseUID = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.firebaseUID) else { return }
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        let userData: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: firebaseUID,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password: CredentialManager.shared.userPassword ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber: CredentialManager.shared.socialSecurityNumber ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.generatedByApi: false,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay: CredentialManager.shared.birthDay ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state: CredentialManager.shared.state ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.isBiometricActive: CredentialManager.shared.isBiometricsEnabled ?? false,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.photoURL: CredentialManager.shared.profilePhotoURL ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pin: CredentialManager.shared.offlinePIN ?? ""
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: userData)
            networkManager.genericRequestToEndpoint(endpoint: .registerUser, method: .POST, headers: headers, body: bodyData, modelResponseType: SignUpGenericModelResponse.self, success: { response in
                completion(true, nil)
            }, failure: { error in
                completion(false, error)
            })
        } catch {
            completion(false, error)
        }
    }
    
    final func insertEmailForAnalytics(email: String, uid: String, completion: @escaping (Bool, Error?) -> Void) {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        let userData: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: email,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: uid
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: userData)
            networkManager.genericRequestToEndpoint(endpoint: .recordEmail, method: .POST, headers: headers, body: bodyData, modelResponseType: GenericModelMessageResponse.self, success: { response in
                completion(true, nil)
            }, failure: { error in
                completion(false, error)
            })
        } catch {
            completion(false, error)
        }
    }
}
