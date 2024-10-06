//
//  LoginViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/02/24.
//

import Alamofire
import Foundation

class LoginViewModel {
    
    let firebaseManager = FirebaseManager()
    let credentialManager = CredentialManager.shared
    let networkManager = NetworkManager.shared
    
    // Response Data
    var meResponseData: [MeInfoResponseData] = []
    
}

extension LoginViewModel {
    final func getAndUpdateUserData(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 401, userInfo: [NSLocalizedDescriptionKey: "Bearer token not found"]))
            return
        }
        
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: "\(bearerToken)",
            Constants.APIEnvironment.APIValuesHeaders.contentType: Constants.APIEnvironment.APIValuesHeaders.applicationJSON
        ]
        
        guard let currentUID = firebaseManager.auth.currentUser?.uid else {
            completion(NSError(domain: "life.unlockmyheart.ios", code: 400, userInfo: [NSLocalizedDescriptionKey: "Current user ID not found"]))
            return
        }
        
        let bodyDict: [String: Any] = [
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            
            networkManager.genericRequestToEndpoint(endpoint: .me, method: .POST, headers: headers, body: bodyData, modelResponseType: MeInfoResponse.self, success: { [weak self] success in
                guard let self = self else { return }
                
                if let userData = success.data?.first {
                    self.meResponseData = success.data ?? []
                    self.credentialManager.userName = userData.name
                    self.credentialManager.userEmail = userData.email
                    self.credentialManager.userPhone = userData.phone
                    self.credentialManager.socialSecurityNumber = userData.socialSecurityNumber
                    self.credentialManager.state = userData.state
                    if let photoURLString = userData.photoURL, !photoURLString.isEmpty, let photoURL = URL(string: photoURLString) {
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
                } else {
                    completion(NSError(domain: "life.unlockmyheart.ios", code: 404, userInfo: [NSLocalizedDescriptionKey: "User data not found"]))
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

// MARK: - Used on PINProviderViewController
extension LoginViewModel {
    final func getAndProcessPinProvider(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
    }
}
