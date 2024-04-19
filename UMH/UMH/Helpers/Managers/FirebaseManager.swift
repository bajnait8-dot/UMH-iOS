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
    
    public final func registerUser(email: String, password: String, completion: @escaping (String?, Error?) -> Void) {
        auth.createUser(withEmail: email, password: password) { authResult, error in
            if let error = error {
                print("Error registering user: \(error.localizedDescription)")
                completion(nil, error)
            } else if let uid = authResult?.user.uid {
                print("User registered successfully. UID: \(uid)")
                completion(uid, nil)
            } else {
                print("No UID found after user registration")
                completion(nil, NSError(domain: "FirebaseAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "No UID found"]))
            }
        }
    }
    
    public final func addMobileUser(uid: String, email: String, password: String, offlinePin: String, completion: @escaping (Bool, Error?) -> Void) {
        let userDocRef = firestore.collection(Constants.FirestoreKeys.mobileUser).document(uid)
        let userData: [String: Any] = [
            Constants.FirestoreKeys.password: password,
            Constants.FirestoreKeys.offlinePin: offlinePin,
            Constants.FirestoreKeys.mail: email,
            Constants.FirestoreKeys.fcmToken: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.FirestoreKeys.platform: Constants.FirestoreKeys.mobilePlatform,
            Constants.FirestoreKeys.generatedByApi: false,
            Constants.FirestoreKeys.name: "",
            Constants.FirestoreKeys.phoneNumber: CredentialManager.shared.userPhone ?? ""
        ]
        
        userDocRef.setData(userData) { error in
            if let error = error {
                print("Error adding mobile user to Firestore: \(error.localizedDescription)")
                completion(false, error)
            } else {
                print("Mobile user added to Firestore successfully")
                completion(true, nil)
            }
        }
    }
    
    public final func updateMobileUser(uid: String, newData: [String: Any], completion: @escaping (Bool, Error?) -> Void) {
        let userDocRef = firestore.collection(Constants.FirestoreKeys.mobileUser).document(uid)
        userDocRef.setData(newData, merge: true) { error in
            if let error = error {
                print("Error updating mobile user in Firestore: \(error.localizedDescription)")
                completion(false, error)
            } else {
                print("Mobile user updated in Firestore successfully")
                completion(true, nil)
            }
        }
    }
    
    public final func verifyPhoneNumber(phone: String, completion: @escaping (Bool, Error?, String?) -> Void) {
        phoneProvider.verifyPhoneNumber(phone, uiDelegate: nil) { verificationID, error in
            if let error = error {
                completion(false, error, nil)
            } else {
                completion(true, nil, verificationID)
            }
        }
    }
    
    public final func verifyVerificationCode(_ verificationID: String, _ verificationCode: String, completion: @escaping (Bool, Error?) -> Void) {
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: verificationCode
        )
        auth.signIn(with: credential) { authResult, error in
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
    
    public final func resetPassword(with email: String, completion: @escaping (Bool, Error?) -> Void) {
        auth.sendPasswordReset(withEmail: email) { error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    public final func getUserData(uid: String, completion: @escaping ([String: Any]?, Error?) -> Void) {
        let userDocRef = firestore.collection(Constants.FirestoreKeys.mobileUser).document(uid)
        userDocRef.getDocument { (document, error) in
            if let error = error {
                completion(nil, error)
            } else if let document = document, document.exists {
                let userData = document.data()
                completion(userData, nil)
            } else {
                completion(nil, NSError(domain: "Firestore", code: 404, userInfo: [NSLocalizedDescriptionKey: "User document not found"]))
            }
        }
    }
}
