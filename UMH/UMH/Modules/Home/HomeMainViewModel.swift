//
//  HomeMainViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/04/24.
//

import Foundation

class HomeMainViewModel {
    
    private let networkManager = NetworkManager.shared
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    let credentialsManager = CredentialManager.shared
    
}
