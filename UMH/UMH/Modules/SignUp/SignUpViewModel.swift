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
    
    func key() -> String {
        switch self {
        case .email:
            return Constants.UserDefaultsKeys.UserDataDefaultsKeys.email
        case .phoneNumber:
            return Constants.UserDefaultsKeys.UserDataDefaultsKeys.phoneNumber
        case .offlinePINAccess:
            return Constants.UserDefaultsKeys.UserDataDefaultsKeys.offlinePINAccess
        case .password:
            return Constants.UserDefaultsKeys.UserDataDefaultsKeys.password
        case .platform:
            return "platform"
        case .pushTokenAPN:
            return "pushTokenAPN"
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
            signUpModel.platform = Constants.FirestoreKeys.mobilePlatform
        case .pushTokenAPN:
            signUpModel.pushTokenAPN = credentialsManager.pushTokenAPN
        }
        
        UserDefaults.standard.set(value, forKey: key.key())
        completion(true)
    }
    
    func uploadDataUsingAPI() {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        
        let bodyDict: [String: Any] = [
            "email": CredentialManager.shared.userEmail ?? "",
            "phone": CredentialManager.shared.userPhone ?? "",
            "name": UserDefaults.standard.string(forKey: "name") ?? "",
            "platform": Constants.FirestoreKeys.mobilePlatform,
            "pushTokenAPN": UserDefaults.standard.string(forKey: Constants.FirestoreKeys.fcmToken) ?? "",
            "password": CredentialManager.shared.userPassword ?? "",
            "pin": CredentialManager.shared.offlinePinAccess ?? ""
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
        dictionary[Constants.FirestoreKeys.phoneNumber] = self.phoneNumber
        dictionary[Constants.FirestoreKeys.offlinePin] = self.offlinePINAccess
        dictionary[Constants.FirestoreKeys.password] = self.password
        dictionary[Constants.FirestoreKeys.name] = self.name
        dictionary[Constants.FirestoreKeys.mobilePlatform] = self.platform
        dictionary[Constants.FirestoreKeys.pushApn] = self.pushTokenAPN
        return dictionary
    }
}
