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
        }
        
        UserDefaults.standard.set(value, forKey: key.key())
        completion(true)
    }
    
    final func uploadDataUsingAPI() {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password: CredentialManager.shared.userPassword ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber: CredentialManager.shared.socialSecurityNumber ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay: CredentialManager.shared.birthDay ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state: CredentialManager.shared.state ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber: CredentialManager.shared.socialSecurityNumber ?? ""
        ]
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.autorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(urlString: "api/registerUser", method: "POST", headers: headers, body: bodyData, modelResponseType: SearchAccountModelResponse.self, success: { data in
                
            }, failure: { error in
                
            })
        } catch {
            
        }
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
    
    final func insertDataIntoFirestoreUsingAPI(completion: @escaping (Bool, Error?) -> Void) {

        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.autorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        let userData: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password: CredentialManager.shared.userPassword ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber: CredentialManager.shared.socialSecurityNumber ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.generatedByApi: "\(false)",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay: CredentialManager.shared.birthDay ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state: CredentialManager.shared.state ?? ""
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: userData)
            networkManager.genericRequestToEndpoint(urlString: "api/registerUser", method: "POST", headers: headers, body: bodyData, modelResponseType: SignUpGenericModelResponse.self, success: { success in
                completion(true, nil)
            }, failure: { error in
                completion(false, error)
            })
        } catch {
            completion(false, error)
        }
    }
}
