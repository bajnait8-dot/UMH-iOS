//
//  FirebaseManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/02/24.
//

import Foundation
import FirebaseAuth
import FirebaseCore
import FirebaseStorage
import FirebaseFunctions
import FirebaseFirestore

final class FirebaseManager: NSObject {
    
    let auth: Auth
    let storage: Storage
    let firestore: Firestore
    let phoneProvider: PhoneAuthProvider
    
    static let shared = FirebaseManager()
    
    override init() {
        self.auth = Auth.auth()
        self.storage = Storage.storage()
        self.firestore = Firestore.firestore()
        self.phoneProvider = PhoneAuthProvider.provider()
        super.init()
    }
    
    public final func registerUser(email: String) {
        
    }
    
    public final func loginUserWithPhone() {
        
    }
    
    public final func loginUserWithEmail() {
        
    }
}
