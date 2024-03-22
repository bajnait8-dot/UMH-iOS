//
//  SignUpViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 06/02/24.
//

import Foundation

class SignUpViewModel {
    
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    
    enum UserKeyModel {
        case email
        case phoneNumber
        case offlinePINAccess
        case password
        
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
            }
        }
    }
    
    // MARK: - This method allows to save data into model and UserDefaults
    func saveDataToModelAndUserDefaults(value: String?, forKey key: UserKeyModel) {
        guard let value = value else {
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
        }
        let defaults = UserDefaults.standard
        defaults.set(value, forKey: key.key())
    }
}
