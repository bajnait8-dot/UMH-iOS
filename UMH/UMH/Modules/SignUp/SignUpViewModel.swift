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
    case offlinePINAccess
    case password
    case platform
    case pushTokenAPN
    case birthDay
    case name
    
    func key() -> String {
        switch self {
        case .email:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email
        case .phoneNumber:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phoneNumber
        case .offlinePINAccess:
            return Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.offlinePINAccess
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
        }
    }
}

class SignUpViewModel {
    
    private let networkManager = NetworkManager.shared
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    let credentialsManager = CredentialManager.shared
    
    func saveDataToModelAndUserDefaults(value: String?, forKey key: UserKeyModel, completion: @escaping (Bool) -> Void) {
        guard let value = value else {
            completion(false)
            return
        }
        
        switch key {
        case .email:
            signUpModel.email = value
        case .phoneNumber:
            signUpModel.phoneNumber = value
        case .offlinePINAccess:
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
        }
        
        UserDefaults.standard.set(value, forKey: key.key())
        completion(true)
    }
    
    func uploadDataUsingAPI() {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phoneNumber: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password: CredentialManager.shared.userPassword ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.offlinePINAccess: CredentialManager.shared.offlinePinAccess ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay: CredentialManager.shared.birthDay ?? ""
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
}

extension SignUpModel {
    func toDictionary() -> [String: Any] {
        var dictionary: [String: Any] = [:]
        dictionary[Constants.FirestoreKeys.emails] = self.email
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phoneNumber] = self.phoneNumber
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.offlinePINAccess] = self.offlinePINAccess
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password] = self.password
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name] = self.name
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform] = Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn] = self.pushTokenAPN
        dictionary[Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay] = self.birthDay
        return dictionary
    }
}
