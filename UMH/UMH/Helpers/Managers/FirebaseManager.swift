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

struct CategoryType {
    let category: String
    let image: String?
    let id: String?
}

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
        return Auth.auth().currentUser != nil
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
    public final func registerUserUsingFirebaseSDK(email: String, password: String, completion: @escaping (String?, Error?) -> Void) {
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
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.socialSecurityNumber: CredentialManager.shared.socialSecurityNumber ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.email: CredentialManager.shared.userEmail ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.pushApn: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.platform: Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.mobileiOSPlatformValue,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.generatedByApi: false,
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.name: CredentialManager.shared.userName ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.phone: CredentialManager.shared.userPhone ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.birthDay: CredentialManager.shared.birthDay ?? "",
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.state: CredentialManager.shared.state ?? ""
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
    
    // MARK: - This verifies the verification code sent by phone to user
    public final func verifyPhoneVerificationCode(verificationID: String, verificationCode: String, completion: @escaping (Bool, Error?) -> Void) {
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: verificationCode
        )
        if let currentUser = auth.currentUser {
            currentUser.link(with: credential) { authResult, error in
                if let error = error {
                    completion(false, error)
                } else {
                    completion(true, nil)
                }
            }
        } else {
            completion(false, NSError(domain: "FirebaseAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "No current user"]))
        }
    }
    
    // MARK: - This verifies the verification code sent by email to user
    public final func verifyEmailVerificationCode(email: String, verificationCode: String, completion: @escaping (Bool, Error?) -> Void) {
        let credential = EmailAuthProvider.credential(withEmail: email, password: verificationCode)
        if let currentUser = auth.currentUser {
            currentUser.link(with: credential) { authResult, error in
                if let error = error {
                    completion(false, error)
                } else {
                    completion(true, nil)
                }
            }
        } else {
            completion(false, NSError(domain: "FirebaseAuth", code: 1, userInfo: [NSLocalizedDescriptionKey: "No current user"]))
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
}

// Extension for SignUP flow
extension FirebaseManager {
    // Fetch States
    public final func fetchStatesForSignUp(completion: @escaping (StatesModel?, Error?) -> Void) {
        let userReference = firestore.collection(Constants.FirestoreKeys.configurationValues).document(Constants.FirestoreKeys.States.statesDocument)
        
        userReference.getDocument(completion: { (document, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            guard let document = document, document.exists else {
                completion(nil, NSError(domain: "Firestore Error", code: 506, userInfo: [NSLocalizedDescriptionKey: "Error getting States Document"]))
                return
            }
            
            if let unitedStatesData = document.data()?[Constants.FirestoreKeys.States.unitedStatesData] as? [String] {
                let statesModel = StatesModel(unitedStates: unitedStatesData)
                completion(statesModel, nil)
            } else {
                completion(nil, NSError(domain: "Firestore Error", code: 507, userInfo: [NSLocalizedDescriptionKey: "United States Data not found or is not an array of strings"]))
            }
        })
    }
}

// MARK: - Extension wich has common shared methods to user around the app
extension FirebaseManager {
    // MARK: - Upload images to firestore
    public final func uploadImageToFirestore(image: UIImage, storageBucket: String, completion: @escaping (Bool, String?, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid, let imageData = image.jpegData(compressionQuality: 0.2) else {
            completion(false, nil, NSError(domain: "UploadImageError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to get user UID or image data"]))
            return
        }
        let profilePhotosRef = storage.reference().child("\(Constants.FirestoreKeys.mobileUser)/\(userUID)/\(storageBucket)")
        let imageName = "profilePhoto_\(Date().timeIntervalSince1970).jpeg"
        let imageRef = profilePhotosRef.child(imageName)
        imageRef.putData(imageData, metadata: nil) { metadata, error in
            if let error = error {
                completion(false, nil, error)
                return
            }
            guard let _ = metadata else {
                completion(false, nil, NSError(domain: "UploadImageError", code: 2, userInfo: [NSLocalizedDescriptionKey: "No metadata returned"]))
                return
            }
            imageRef.downloadURL { url, error in
                if let error = error {
                    completion(false, nil, error)
                    return
                }
                guard let url = url else {
                    completion(false, nil, NSError(domain: "UploadImageError", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to get download URL"]))
                    return
                }
                completion(true, url.absoluteString, nil)
            }
        }
    }
    
    // MARK: - This helps me to upload any file to firestore
    public final func uploadFileToFirestore(content: Any, storageBucket: String, completion: @escaping (Bool, String?, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else {
            completion(false, nil, NSError(domain: "UploadError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to get user UID"]))
            return
        }
        
        let profilePhotosRef = storage.reference().child("\(Constants.FirestoreKeys.mobileUser)/\(userUID)/\(storageBucket)")
        let contentName = "content_\(Date().timeIntervalSince1970)"
        
        var data: Data?
        var fileName: String
        let metadata = StorageMetadata()
        
        if let image = content as? UIImage, let imageData = image.jpegData(compressionQuality: 0.2) {
            data = imageData
            fileName = "\(contentName).jpeg"
            metadata.contentType = "image/jpeg"
        } else if let fileURL = content as? URL, let fileData = try? Data(contentsOf: fileURL) {
            data = fileData
            fileName = fileURL.lastPathComponent
            metadata.contentType = fileURL.mimeType()
        } else {
            completion(false, nil, NSError(domain: "UploadError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid content type"]))
            return
        }
        
        guard let uploadData = data else {
            completion(false, nil, NSError(domain: "UploadError", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to convert content to data"]))
            return
        }
        
        let contentRef = profilePhotosRef.child(fileName)
        
        contentRef.putData(uploadData, metadata: metadata) { metadata, error in
            if let error = error {
                completion(false, nil, error)
                return
            }
            
            guard let _ = metadata else {
                completion(false, nil, NSError(domain: "UploadError", code: 4, userInfo: [NSLocalizedDescriptionKey: "No metadata returned"]))
                return
            }
            
            contentRef.downloadURL { url, error in
                if let error = error {
                    completion(false, nil, error)
                    return
                }
                
                guard let url = url else {
                    completion(false, nil, NSError(domain: "UploadError", code: 5, userInfo: [NSLocalizedDescriptionKey: "Failed to get download URL"]))
                    return
                }
                
                completion(true, url.absoluteString, nil)
            }
        }
    }
}

// MARK: - Cards extension
extension FirebaseManager {
    // MARK: - Fetch destinations names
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
    
    // MARK: - Post names on firestore
    public final func postDestinationsListsNames(request: [DestinationsModel]?, completion: @escaping (Bool, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else { return }
        var recordData: [String: Any] = [:]
        if let request = request {
            for (index, datamodel) in request.enumerated() {
                let recordDictionary: [String: Any] = [
                    Constants.FirestoreKeys.DestinationsCollection.destinationsNames: datamodel.destinationsNames ?? ""
                ]
                recordData["record\(index)"] = recordDictionary
            }
        }
        
        let userReference = firestore.collection(Constants.FirestoreKeys.mobileUser).document(userUID).collection(Constants.FirestoreKeys.DestinationsCollection.destinations).document()
        userReference.setData(recordData, merge: true) { error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    // MARK: - This fetch all cards stored in database
    public final func fetchCardsLists(completion: @escaping ([CardsModel]?, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else { return }
        let userReference = firestore.collection(Constants.FirestoreKeys.mobileUser).document(userUID)
        let destinationReference = userReference.collection(Constants.FirestoreKeys.CardsCollection.cards)
        destinationReference.getDocuments(completion: { (snapshot, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let snapshot = snapshot else {
                completion(nil, NSError(domain: "Firestore Error", code: 502, userInfo: [NSLocalizedDescriptionKey: "Error by getting cards"]))
                return
            }
            var cards: [CardsModel] = []
            for document in snapshot.documents {
                let data = document.data()
                let title = data[Constants.FirestoreKeys.CardsCollection.title] as? String ?? ""
                let message = data[Constants.FirestoreKeys.CardsCollection.message] as? String ?? ""
                let fileURL = data[Constants.FirestoreKeys.CardsCollection.fileURL] as? String ?? ""
                let dateAddedTimestamp = data[Constants.FirestoreKeys.CardsCollection.dateAdded] as? Timestamp
                let dateAdded: Date? = dateAddedTimestamp?.dateValue()
                let card = CardsModel(dateAdded: dateAdded, message: message, fileURL: fileURL, title: title)
                cards.append(card)
            }
            completion(cards, nil)
        })
    }
    
    // MARK: - POST a card to Firestore
    public final func addCardToList(card: CardsModel, completion: @escaping (Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else {
            return
        }
        
        let userReference = firestore.collection(Constants.FirestoreKeys.mobileUser).document(userUID)
        let destinationReference = userReference.collection(Constants.FirestoreKeys.CardsCollection.cards)
        
        let cardData: [String: Any] = [
            Constants.FirestoreKeys.CardsCollection.title: card.title ?? "",
            Constants.FirestoreKeys.CardsCollection.message: card.message ?? "",
            Constants.FirestoreKeys.CardsCollection.fileURL: card.fileURL ?? "",
            Constants.FirestoreKeys.CardsCollection.dateAdded: Timestamp(date: card.dateAdded ?? Date()),
            Constants.FirestoreKeys.CardsCollection.destination: card.destination ?? "",
            Constants.FirestoreKeys.CardsCollection.cardType: card.cardType ?? ""
        ]
        
        destinationReference.addDocument(data: cardData) { error in
            if let error = error {
                completion(error)
            } else {
                completion(nil)
            }
        }
    }
    
    // MARK: - Fetch the cards types
    func fetchCardsTypes(completion: @escaping ([CategoryType]?) -> Void) {
        let selectedLanguageCode = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.selectedLanguage) ?? "en"
        let docRef = firestore.collection(Constants.FirestoreKeys.configurationValues).document(Constants.FirestoreKeys.CategoryType.collectionName)
        docRef.getDocument { (document, error) in
            if error != nil {
                completion(nil)
                return
            }
            
            guard let document = document, document.exists else {
                completion(nil)
                return
            }
            
            let data = document.data()
            let fieldKey = selectedLanguageCode == "es-MX" ? Constants.FirestoreKeys.CategoryType.categoryTypeEs : Constants.FirestoreKeys.CategoryType.categoryTypeEn
            
            if let categoriesArray = data?[fieldKey] as? [[String: Any]] {
                let categories = categoriesArray.compactMap { dict -> CategoryType? in
                    let category = dict["category"] as? String
                    let image = dict["image"] as? String
                    let id = dict["id"] as? String
                    return CategoryType(category: category ?? "", image: image, id: id)
                }
                completion(categories)
            } else {
                completion(nil)
            }
        }
    }
}

// MARK: - Record loved person
extension FirebaseManager {
    // Record loved names
    public final func recordLovedPerson(dataModel: [RecordMemberModel]?, completion: @escaping (Bool, Error?) -> Void) {
        guard let userUID = auth.currentUser?.uid else {
            completion(false, NSError(domain: "UMH", code: 503, userInfo: [NSLocalizedDescriptionKey: "User not logged in"]))
            return
        }
        
        var recordData: [String: Any] = [:]
        
        if let dataModel = dataModel {
            for (index, recordMember) in dataModel.enumerated() {
                let recordDictionary: [String: Any] = [
                    Constants.FirestoreKeys.LovedPersonCollection.lovedPersonEmail: recordMember.emailMember ?? "",
                    Constants.FirestoreKeys.LovedPersonCollection.lovedPersonName: recordMember.fullNameMember ?? "",
                    Constants.FirestoreKeys.LovedPersonCollection.lovedPersonPhone: recordMember.phoneMember ?? "",
                    Constants.FirestoreKeys.LovedPersonCollection.lovedPersonRelationShip: recordMember.relationshipMember ?? ""
                ]
                recordData["record\(index)"] = recordDictionary
            }
        }
        
        let userReference = firestore.collection(Constants.FirestoreKeys.mobileUser).document(userUID).collection(Constants.FirestoreKeys.LovedPersonCollection.lovedPersonCollection).document()
        
        userReference.setData(recordData, merge: true) { error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
}

// MARK: - Used in the Onboarding
extension FirebaseManager {
    public final func fetchTermsAndConditions(completion: @escaping (PrivacyLinksModel?, Error?) -> Void) {
        let userReference = firestore.collection(Constants.FirestoreKeys.configurationValues).document(Constants.FirestoreKeys.Links.linksCollection)
        userReference.getDocument { (document, error) in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let document = document, document.exists else {
                completion(nil, NSError(domain: "Firestore Error", code: 504, userInfo: [NSLocalizedDescriptionKey: "Error getting document"]))
                return
            }
            
            guard let data = document.data() else {
                completion(nil, NSError(domain: "Firestore Error", code: 505, userInfo: [NSLocalizedDescriptionKey: "No data found in document"]))
                return
            }
            
            
            if let privacyURL = data[Constants.FirestoreKeys.Links.privacyURL] as? String,
               let termsAndConditionsURL = data[Constants.FirestoreKeys.Links.termsAndConditionsURL] as? String {
                let onboardingModel = PrivacyLinksModel(privacyURL: privacyURL, termsAndConditionsURL: termsAndConditionsURL)
                completion(onboardingModel, nil)
            } else {
                completion(nil, NSError(domain: "Firestore Error", code: 506, userInfo: [NSLocalizedDescriptionKey: "Privacy URL or Terms and Conditions URL not found or not valid"]))
            }
        }
    }
}
