//
//  HomeMainViewModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/04/24.
//

import Alamofire
import Foundation

class HomeMainViewModel {
    
    private let networkManager = NetworkManager.shared
    let firebaseManager = FirebaseManager()
    var signUpModel = SignUpModel()
    let credentialManager = CredentialManager.shared
    
    // Models
    var statisticsModel: StatisticsResponseData?
    var cardsListModel: [CardsResponseData] = []
    
}

extension HomeMainViewModel {
    // Get statistics
    final func getStatistics(completion: @escaping (Error?) -> Void) {
        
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
            Constants.UserDefaultsKeys.UserDefaultsDataStorageKeys.uid: currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .statisticsForhome, method: .POST, headers: headers, body: bodyData, modelResponseType: StatisticsResponse.self, success: { [weak self] success in
                self?.statisticsModel = success.data
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
    
    // Get all cards
    final func getAllCards(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = credentialManager.bearerToken else { return }
        let headers = [
            Constants.APIEnvironment.APIValuesHeaders.authorization: bearerToken,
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
            networkManager.genericRequestToEndpoint(endpoint: .getAllLetters, method: .POST, headers: headers, body: bodyData, modelResponseType: CardsResponse.self, success: { success in
                self.cardsListModel = success.data
                completion(nil)
            }, failure: { error in
                completion(error)
            })
        } catch {
            completion(error)
        }
    }
}

extension HomeMainViewModel {
    func getAndUpdateUserData(completion: @escaping (Error?) -> Void) {
        guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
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
            "uid": currentUID
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            networkManager.genericRequestToEndpoint(endpoint: .me, method: .POST, headers: headers, body: bodyData, modelResponseType: MeInfoResponse.self, success: { success in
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
