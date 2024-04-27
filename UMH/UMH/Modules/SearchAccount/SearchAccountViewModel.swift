//
//  SearchAccountViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/03/24.
//

import Foundation

class SearchAccountViewModel {
    
    private let networkManager = NetworkManager.shared
    var firebaseManager = FirebaseManager()
    var searchData: [SearchAccountType: String] = [:]
    let credentialsManager = CredentialManager.shared
    
    func searchSpecificUser(completion: @escaping (Result<SearchAccountModelResponse, Error>) -> Void) {
        guard let email = searchData[.email], let phone = searchData[.phone], let name = searchData[.name] else {
            return
        }
        
        let bodyDict: [String: Any] = [
            "email": email,
            "phone": phone,
            "name": name,
            "collections": [
                Constants.FirestoreKeys.mobileUser,
                Constants.FirestoreKeys.emails
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
                return
            }
            let headers = [
                Constants.APIEnvironment.APIValuesHeaders.autorization: "\(bearerToken)",
                Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
            ]
            networkManager.genericRequestToEndpoint(urlString: "api/searchSpecificUser", method: "POST", headers: headers, body: bodyData, modelResponseType: SearchAccountModelResponse.self, success: { data in
                    completion(.success(data))
                }, failure: { error in
                    completion(.failure(error))
                }
            )
        } catch {
            completion(.failure(error))
        }
    }
    
    func loginWithAccount(email: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        firebaseManager.loginUserIntoFirebase(email: email, password: password, completion: { result, error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        })
    }
}
