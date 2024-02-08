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
    
    public final func registerUser(email: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        auth.createUser(withEmail: email, password: password) { authResult, error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    public final func verifyPhoneNumber(phone: String, completion: @escaping (Bool, Error?) -> Void) {
        phoneProvider.verifyPhoneNumber(phone, uiDelegate: nil) { verificationID, error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    public final func signIn(email: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        auth.signIn(withEmail: email, password: password) { authResult, error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    public final func signOut(completion: @escaping (Bool, Error?) -> Void) {
        do {
            try auth.signOut()
            completion(true, nil)
        } catch let error {
            print("Error al cerrar sesión: \(error.localizedDescription)")
            completion(false, error)
        }
    }
}
