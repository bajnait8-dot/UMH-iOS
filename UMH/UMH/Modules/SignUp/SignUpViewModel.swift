//
//  SignUpViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 06/02/24.
//

import Foundation

class SignUpViewModel {
    
    let firebaseManager = FirebaseManager()
    
    // MARK: - Variables to register user
    var email: String = ""
    var phone: String = ""
    var password: String = ""
    var verificationCode: String = ""
    
    
}
