//
//  RecordMemberViewmodel.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/04/24.
//

import Foundation

final class RecordMemberViewmodel {
    
    let credentialManager = CredentialManager.shared
    let firebaseManager = FirebaseManager()
    let networkManager = NetworkManager.shared
    
    // Relationships
    var familiarRelationships: [String] = []
}

// MARK: - Add family member
extension RecordMemberViewmodel {
    final func addFamilyMember(email: String?, name: String?, phone: String?, relationship: String?, imageUrl: String?, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        guard let familyTreeInternalValue = credentialManager.idGeneratedToUseOnfamilyTree else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection: [
                [
                    Constants.APIEnvironment.AddFamilyMembersInformation.email: email ?? "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.name: name ?? "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.phone: phone ?? "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.relationShip: relationship ?? "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.parentOf: "\(familyTreeInternalValue)",
                    Constants.APIEnvironment.AddFamilyMembersInformation.childOf: "\(familyTreeInternalValue)",
                    Constants.APIEnvironment.AddFamilyMembersInformation.memberID: currentUID,
                    
                    // Additional values for family tree
                    Constants.APIEnvironment.AddFamilyMembersInformation.id: 0,
                    Constants.APIEnvironment.AddFamilyMembersInformation.gender: 1,
                    Constants.APIEnvironment.AddFamilyMembersInformation.description: "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.osisRef: "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.birthYear: 2024,
                    Constants.APIEnvironment.AddFamilyMembersInformation.deathYear: 2024,
                    Constants.APIEnvironment.AddFamilyMembersInformation.birthPlaceID: 2024,
                    Constants.APIEnvironment.AddFamilyMembersInformation.deathPlaceID: 2024,
                    Constants.APIEnvironment.AddFamilyMembersInformation.alsoCalled: "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.writerOf: "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.partnerOf: "\(familyTreeInternalValue)",
                    Constants.APIEnvironment.AddFamilyMembersInformation.knows: "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.dateAdded: "",
                    Constants.APIEnvironment.AddFamilyMembersInformation.imageUrl: imageUrl ?? ""
                ]
            ]
        ]
        
        // API request
        do {
            var bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            if var jsonObject = try JSONSerialization.jsonObject(with: bodyData, options: []) as? [String: Any] {
                if let members = jsonObject.removeValue(forKey: Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection) {
                    jsonObject[Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection] = members
                }
                bodyData = try JSONSerialization.data(withJSONObject: jsonObject)
            }
            networkManager.genericRequestToEndpoint(endpoint: .addFamilyMember, method: .POST, headers: headers, body: bodyData, modelResponseType: AddFamilyMemberResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    final func fetchFamiliarRelationShips(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        let selectedLanguageCode = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.selectedLanguage)?.lowercased() ?? "en"
        
        let languageEnum: Language
        switch selectedLanguageCode {
        case "en", "en-us":
            languageEnum = .english(.us)
        case "es-mx":
            languageEnum = .spanish(.mx)
        default:
            completion(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid language code"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.FirestoreKeys.LanguageCodeField.languageCodeBody: selectedLanguageCode
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .getFamiliarrelationShips, method: .POST, headers: headers, body: bodyData, modelResponseType: RelationShipsResponse.self, success: { success in
                completion(nil)
                self.familiarRelationships = success.data ?? []
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

// MARK: - Add new contact
extension RecordMemberViewmodel {
    final func addContact(name: String?, email: String?, phone: String?, address: String?, contactType: String?, completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID,
            Constants.APIEnvironment.ContactInformation.contactCollection: [
                [
                    Constants.APIEnvironment.ContactInformation.contactEmail: email,
                    Constants.APIEnvironment.ContactInformation.contactName: name,
                    Constants.APIEnvironment.ContactInformation.contactPhone: phone,
                    Constants.APIEnvironment.ContactInformation.contactType: contactType,
                    Constants.APIEnvironment.ContactInformation.contactAddress: address
                ]
            ]
        ]
        
        do {
            var bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            if var jsonObject = try JSONSerialization.jsonObject(with: bodyData, options: []) as? [String: Any] {
                if let members = jsonObject.removeValue(forKey: Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection) {
                    jsonObject[Constants.APIEnvironment.AddFamilyMembersInformation.membersCollection] = members
                }
                bodyData = try JSONSerialization.data(withJSONObject: jsonObject)
            }
            networkManager.genericRequestToEndpoint(endpoint: .registerNewContact, method: .POST, headers: headers, body: bodyData, modelResponseType: ContactAddedResponse.self, success: { success in
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}
