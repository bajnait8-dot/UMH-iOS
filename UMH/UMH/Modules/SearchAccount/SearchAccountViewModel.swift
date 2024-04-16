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
    
    func searchSpecificUser(completion: @escaping (Result<SearchAccountModelResponse, Error>) -> Void) {
        guard let email = searchData[.email], let phone = searchData[.phone], let name = searchData[.name] else {
            return
        }
        
        let bodyDict: [String: Any] = [
            "email": email,
            "phone": phone,
            "name": name,
            "collections": ["mobile_user", "emails"]
        ]
        
        do {
            let bodyData = try JSONSerialization.data(withJSONObject: bodyDict)
            guard let bearerToken = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.bearerToken) else {
                return
            }
            let headers = [
                "Authorization": "\(bearerToken)",
                "Content-Type": "application/json"
            ]
            networkManager.genericRequestToEndpoint(
                urlString: "api/searchSpecificUser",
                method: "POST",
                headers: headers,
                body: bodyData,
                modelType: SearchAccountModelResponse.self,
                success: { data in
                    completion(.success(data))
                },
                failure: { error in
                    completion(.failure(error))
                }
            )
        } catch {
            completion(.failure(error))
        }
    }
}
