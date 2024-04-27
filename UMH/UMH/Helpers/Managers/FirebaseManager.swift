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
    
    static let shared = FirebaseManager()
    
    let auth: Auth
    let storage: Storage
    let firestore: Firestore
    let phoneProvider: PhoneAuthProvider
    
    // Listener of user
    private var user: User?
    private var authStateListenerHandle: AuthStateDidChangeListenerHandle?
    var isLoggedIn: Bool {
        return user != nil
    }
    
    override init() {
        self.auth = Auth.auth()
        self.storage = Storage.storage()
        self.firestore = Firestore.firestore()
        self.phoneProvider = PhoneAuthProvider.provider()
        super.init()
    }
    
    public final func startListeningAuthState() {
        authStateListenerHandle = auth.addStateDidChangeListener { [weak self] (_, user) in
            self?.user = user
            NotificationCenter.default.post(name: .sessionStateChanged, object: nil)
        }
    }
    
    public final func stopListeningAuthState() {
        if let handle = authStateListenerHandle {
            auth.removeStateDidChangeListener(handle)
            authStateListenerHandle = nil
        }
    }
    
    // MARK: - Register user in signUp flow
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
    
    // MARK: - Fetch userData
    public final func fetchUserData(uid: String, completion: @escaping (UserInformationModelResponse?, Error?) -> Void) {
        firestore.collection(Constants.FirestoreKeys.mobileUser).document(uid).getDocument { document, error in
            if let error = error {
                completion(nil, error)
                return
            }
            
            if let document = document, document.exists {
                do {
                    let userData = try document.data(as: UserInformationModelResponse.self)
                    completion(userData, nil)
                } catch {
                    completion(nil, error)
                }
            } else {
                let error = NSError(domain: "FirebaseManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "No se encontraron datos para el usuario con UID: \(uid)"])
                completion(nil, error)
            }
        }
    }
    
    // MARK: - This method add all the user information into mobile_user/UID/ collection
    public final func addMobileUserDataIntoFirestore(uid: String, completion: @escaping (Bool, Error?) -> Void) {
        let userDocRef = firestore.collection(Constants.FirestoreKeys.mobileUser).document(uid)
        let userData: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.password: CredentialManager.shared.userPassword ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.offlinePINAccess: CredentialManager.shared.offlinePinAccess ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.generatedByApi: false,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phoneNumber: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay: CredentialManager.shared.birthDay ?? ""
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
    
    // MARK: - This updates all user information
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
    
    // MARK: - Called when needs to verify user phone
    public final func verifyPhoneNumber(phone: String, completion: @escaping (Bool, Error?, String?) -> Void) {
        phoneProvider.verifyPhoneNumber(phone, uiDelegate: nil) { verificationID, error in
            if let error = error {
                completion(false, error, nil)
            } else {
                completion(true, nil, verificationID)
            }
        }
    }
    
    // MARK: - This verifies the verification code sended by email to user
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
    
    // MARK: - Login user
    public final func loginUserIntoFirebase(email: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        auth.signIn(withEmail: email, password: password) { authResult, error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    // MARK: - Logout user
    public final func signOut(completion: @escaping (Bool, Error?) -> Void) {
        do {
            try auth.signOut()
            completion(true, nil)
        } catch let error {
            print("Error al cerrar sesión: \(error.localizedDescription)")
            completion(false, error)
        }
    }
    
    // MARK: - Reset password
    public final func resetPassword(with email: String, completion: @escaping (Bool, Error?) -> Void) {
        auth.sendPasswordReset(withEmail: email) { error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    // MARK: - Upload images to firestore
    public final func uploadImageToFirestore(image: UIImage, storageBucket: String, completion: @escaping (Bool, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid, let imageData = image.jpegData(compressionQuality: 0.2) else { return }
        let profilePhotosRef = storage.reference().child("\(Constants.FirestoreKeys.mobileUser)/\(userUID)/\(storageBucket)")
        let imageName = "profilePhoto_\(Date().timeIntervalSince1970).jpeg"
        let imageRef = profilePhotosRef.child(imageName)
        imageRef.putData(imageData, metadata: nil) { metadata, error in
            guard let _ = metadata else { return }
            print("Photo uploaded success \(profilePhotosRef.child(imageName))")
        }
    }
    
    public final func fetchDestinationsLists(completion: @escaping (DestinationsModel?, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else { return }
        let userRef = firestore.collection(Constants.FirestoreKeys.mobileUser).document(userUID)
        let destinationsRef = userRef.collection(Constants.FirestoreKeys.DestinationsCollection.destinations)
        destinationsRef.getDocuments { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            guard let snapshot = snapshot else {
                completion(nil, NSError(domain: "Firestore Error", code: 500, userInfo: [NSLocalizedDescriptionKey: "Error getting Destinations Lists"]))
                return
            }
            var destinationsNames: [String] = []
            for document in snapshot.documents {
                if let destinationsData = document.data()[Constants.FirestoreKeys.DestinationsCollection.destinationsNames] as? [String] {
                    destinationsNames.append(contentsOf: destinationsData)
                }
            }
            let destinationsModel = DestinationsModel(destinationsNames: destinationsNames)
            completion(destinationsModel, nil)
        }
    }
    
    public final func fetchCardsTypesLists(completion: @escaping (CardsTypesModel?, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else { return }
        let userReference = firestore.collection(Constants.FirestoreKeys.mobileUser).document(userUID)
        let destinationReference = userReference.collection(Constants.FirestoreKeys.CardsTypesCollection.cardsTypesMainCollection)
        destinationReference.getDocuments(completion: { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            guard let snapshot = snapshot else {
                completion(nil, NSError(domain: "Firestore Error", code: 500, userInfo: [NSLocalizedDescriptionKey: "Error by getting DestinationCards lists"]))
                return
            }
            var destinationCardType: [String] = []
            for document in snapshot.documents {
                if let destinationData = document.data()[Constants.FirestoreKeys.CardsTypesCollection.cardsTypesLists] as? [String] {
                    destinationCardType.append(contentsOf: destinationData)
                }
            }
            let cardsTypesDestination = CardsTypesModel(cardsTypesLists: destinationCardType)
            completion(cardsTypesDestination, nil)
        })
    }
}

extension NSNotification.Name {
    static let sessionStateChanged = NSNotification.Name("sessionStateChanged")
}
