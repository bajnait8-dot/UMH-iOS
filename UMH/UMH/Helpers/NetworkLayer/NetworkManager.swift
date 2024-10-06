//
//  NetworkManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/03/24.
//

import UIKit
import Alamofire
import Foundation

struct API {
    static let baseURL = Constants.APIEnvironment.endpoint
}

struct ImageAPI {
    static let clientID = Constants.APIEnvironment.Secrets.clientID
    static let clientSecret = Constants.APIEnvironment.Secrets.secretKey
    static let baseURL = Constants.APIEnvironment.endpoint
}

enum Endpoints: String {
    case newToken = "api/newToken"
    case registerUser = "api/msusers/register_user"
    case recordEmail = "api/recordEmail"
    case searchSpecificUser = "api/searchSpecificUser"
    case me = "api/msusers/me"
    case updateProfileData = "api/msusers/update_profile_user"
    
    // MSUsers
    case retrieveFamilyMembersInformation = "api/msusers/retrieve_familiar_information"
    case addFamilyMember = "api/msusers/add_familiar"
    case deleteFamilyMember = "api/msusers/delete_familiar"
    case updateFamilyMemberInformation = "api/msusers/update_familiar"
    
    // MSLetters
    case registerNewLetter = "api/msletters/register_letter"
    case getAllLetters = "api/msletters/get_letters"
    case deleteLetter = "api/msletters/delete_letter"
    case updateLetter = "api/msletters/update_letter"
    
    // MSContacts
    case registerNewContact = "api/mscontacts/new_contact"
    case getRegisteredContacts = "api/mscontacts/get_contacts"
    case deleteContact = "api/mscontacts/delete_contact"
    case updateContact = "api/mscontacts/update_contact"
    
    // MSFavorites
    case registerFavorite = "api/msfavorites/register_favorite"
    case getAllFavorites = "api/msfavorites/get_favorites"
    case deleteFavorite = "api/msfavorites/delete_favorite"
    case updateFavorite = "api/msfavorites/update_favorite"
    
    // Distributions
    case registerNewdistribution = "api/msdistributions/register_distribution"
    case getAllDistributions = "api/msdistributions/get_distributions"
    case deleteDistribution = "api/msdistributions/delete_distribution"
    case updateDistribution = "api/msdistributions/update_distribution"
    
    // MSGifts
    case registerNewGift = "api/msgifts/register_gift"
    case getAllGifts = "api/msgifts/get_gifts"
    case deleteGift = "api/msgifts/delete_gift"
    case updateGift = "api/msgifts/update_gift"
    
    // MSNotes
    case registerNewNote = "api/msnotes/register_note"
    case getAllNotes = "api/msnotes/get_notes"
    case deleteNote = "api/msnotes/delete_note"
    case updateNote = "api/msnotes/update_note"
    
    // MSTask
    case registerNewTask = "api/mstasks/register_task"
    case getAlltask = "api/mstasks/get_tasks"
    case deleteTask = "api/mstasks/delete_task"
    case updateTask = "api/mstasks/update_task"
    
    // MSLegacy
    case registerNewLegacyContact = "api/mslegacy/register_legacy_contact"
    case getAllLegacyContacts = "api/mslegacy/get_legacy_contacts"
    case deleteLegacyContact = "api/mslegacy/delete_legacy_contact"
    case updateLegacyContact = "api/mslegacy/update_legacy_contact"
    
    // MSConfigurations
    case getLinks = "api/msconfigurations/get_links"
    case getFamiliarrelationShips = "api/msconfigurations/get_familiar_relationships"
    case getContactTypes = "api/msconfigurations/get_contact_types"
    case getCategoryTypes = "api/msconfigurations/get_category_types"
    case getCategoriesOfSpecialOcassions = "api/msconfigurations/get_special_ocassion_types"
    case getPinProvider = "api/msconfigurations/get_pin_provider"
    
    // Statistics
    case statisticsForhome = "apI/statistics/get_statistics"
    
    // MSUtils
    case fetchFammilyTree = "api/msutils/family_tree"
}

enum HTTPMethods: String {
    case GET = "GET"
    case POST = "POST"
    case PATCH = "PATCH"
    case DELETE = "DELETE"
}

class NetworkManager {
    static let shared = NetworkManager(baseURL: URL(string: API.baseURL)!)
    
    let baseURL: URL
    
    var activityIndicator: UIActivityIndicatorView?
    
    typealias JSONDictionary = [String: Any]
    typealias JSONArray = [Any]
    
    typealias SuccessHandler = (_ json: Any) -> Void
    typealias ImageSuccessHandler = (_ image: UIImage) -> Void
    typealias ErrorHandler = (_ error: Error) -> Void
    
    private init(baseURL: URL) {
        self.baseURL = baseURL
    }
    
    func genericRequestToEndpoint<Model: Decodable>(
        endpoint: Endpoints,
        method: HTTPMethods,
        headers: [String: String]? = nil,
        body: Data? = nil,
        modelResponseType: Model.Type,
        success: @escaping (Model) -> Void,
        failure: @escaping (Error) -> Void
    ) {
        let url = baseURL.appendingPathComponent(endpoint.rawValue)
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body
        
        if let headers = headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
        
        AF.request(request).responseData { response in
            switch response.result {
            case .success(let data):
                if let httpResponse = response.response,
                   (200..<206).contains(httpResponse.statusCode) || httpResponse.statusCode == 202 {
                    if httpResponse.statusCode == 202 {
                        let emptyDataResponse = """
                        {
                            "message": "No data available",
                            "data": []
                        }
                        """.data(using: .utf8)!
                        
                        self.decodeResponse(data: emptyDataResponse, modelType: Model.self, success: success, failure: failure)
                    } else {
                        self.decodeResponse(data: data, modelType: Model.self, success: success, failure: failure)
                    }
                } else {
                    let statusCode = response.response?.statusCode ?? 0
                    failure(NSError(domain: "HTTP Response Error", code: statusCode, userInfo: nil))
                }
            case .failure(let error):
                failure(error)
            }
        }
    }
    
    private func decodeResponse<Model: Decodable>(data: Data, modelType: Model.Type, success: @escaping (Model) -> Void, failure: @escaping (Error) -> Void) {
        do {
            let decoder = JSONDecoder()
            let model = try decoder.decode(Model.self, from: data)
            success(model)
        } catch {
            failure(error)
        }
    }
}

extension Data {
    mutating func appendString(str: String) {
        if let data = str.data(using: .utf8, allowLossyConversion: true) {
            append(data)
        }
    }
}
