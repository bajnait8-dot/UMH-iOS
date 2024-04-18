//
//  SignUpViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 06/02/24.
//

import Foundation

class SignUpViewModel {
    
    private let networkManager = NetworkManager.shared
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    
    enum UserKeyModel {
        
        case email
        case phoneNumber
        case offlinePINAccess
        case password
        case platform
        
        func key() -> String {
            switch self {
            case .email:
                return "email"
            case .phoneNumber:
                return "phoneNumber"
            case .offlinePINAccess:
                return "offlinePINAccess"
            case .password:
                return "password"
            case .platform:
                return "platform"
            }
        }
    }
    
    // MARK: - This method allows to save data into model and UserDefaults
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
        }
        
        let defaults = UserDefaults.standard
        defaults.set(value, forKey: key.key())
        if defaults.synchronize() {
            completion(true)
        } else {
            completion(false)
        }
    }
    
    func uploadDataUsingAPI() {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
            return
        }
        
        let bodyDict: [String: Any] = [
            "email": UserDefaults.standard.string(forKey: "email") ?? "",
            "phone": UserDefaults.standard.string(forKey: "phone") ?? "",
            "name": UserDefaults.standard.string(forKey: "name") ?? "",
            "platform": Constants.FirestoreKeys.mobilePlatform,
            "pushTokenAPN": UserDefaults.standard.string(forKey: Constants.FirestoreKeys.fcmToken) ?? "",
            "password": UserDefaults.standard.string(forKey: "password") ?? "",
            "pin": UserDefaults.standard.string(forKey: "offlinePINAccess") ?? ""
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
