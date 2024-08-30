//
//  SearchAccountViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/03/24.
//

import Foundation
import Alamofire

class SearchAccountViewModel {
    
    private let networkManager = NetworkManager.shared
    var firebaseManager = FirebaseManager()
    var searchData: [SearchAccountType: String] = [:]
    let credentialManager = CredentialManager.shared
    
    // Models
    var meInfoResponseModel: [MeInfoResponseData] = []
    var searchModel : [SearchAccountModelResponseResult] = []
    
}

extension SearchAccountViewModel {
    final func searchSpecificUser(completion: @escaping (Error?) -> Void) {
        guard let email = searchData[.email], let phone = searchData[.phone], let name = searchData[.name] else {
            return
        }
        
        let bodyDict: [String: Any] = [
            "email": email,
            "phone": phone,
            "name": name,
            "collections": [
                Constants.FirestoreKeys.mobileUser
            ]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
                return
            }
            let headers = [
                Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
                Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
            ]
            networkManager.genericRequestToEndpoint(endpoint: .searchSpecificUser, method: .POST, headers: headers, body: bodyData, modelResponseType: SearchAccountModelResponse.self, success: { success in
                self.searchModel = success.results ?? []
                completion(nil)
            }, failure: { error in
                completion(error)
            }
            )
        } catch {
            completion(error)
        }
    }
    
    final func loginWithAccount(email: String, password: String, completion: @escaping (Bool, Error?) -> Void) {
        firebaseManager.loginUserIntoFirebase(email: email, password: password, completion: { result, error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        })
    }
    
    final func temporaryFetchMeInfo(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = searchModel.first?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .me, method: .POST, headers: headers, body: bodyData, modelResponseType: MeInfoResponse.self, success: { success in
                self.meInfoResponseModel = success.data ?? []
                self.credentialManager.userName = success.data?.first?.name
                self.credentialManager.userEmail = success.data?.first?.email
                self.credentialManager.userPhone = success.data?.first?.phone
                self.credentialManager.socialSecurityNumber = success.data?.first?.socialSecurityNumber
                self.credentialManager.state = success.data?.first?.state
                if let photoURLString = success.data?.first?.photoURL, !photoURLString.isEmpty, let photoURL = URL(string: photoURLString) {
                    self.downloadImage(with: photoURL) { image, error in
                        if let image = image {
                            self.credentialManager.userProfileImage = image
                        }
                        completion(error)
                    }
                } else {
                    self.credentialManager.userProfileImage = nil
                    completion(nil)
                }
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    private func downloadImage(with url: URL, completion: @escaping (UIImage?, Error?) -> Void) {
        AF.request(url).responseData { response in
            switch response.result {
            case .success(let data):
                if let image = UIImage(data: data) {
                    completion(image, nil)
                } else {
                    completion(nil, NSError(domain: "life.unlockmyheart.ios", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to convert data to image"]))
                }
            case .failure(let error):
                completion(nil, error)
            }
        }
    }
}
