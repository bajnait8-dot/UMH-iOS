//
//  NetworkManager.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/03/24.
//

import UIKit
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
    
    // Statistics
    case statisticsForhome = "apI/statistics/get_statistics"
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
    
    lazy var defaultSession: URLSession = {
        
        let config = URLSessionConfiguration.default
        config.httpAdditionalHeaders = ["Content-Type": "application/json; charset=UTF-8"]
        return URLSession(configuration: config, delegate: nil, delegateQueue: nil)
        
    }()
    
    lazy var ephemeralSession: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        return URLSession(configuration: config, delegate: nil, delegateQueue: nil)
    }()
    
    lazy var backgroundSession: URLSession = {
        let config = URLSessionConfiguration.background(withIdentifier: "background")
        return URLSession(configuration: config, delegate: nil, delegateQueue: nil)
    }()
    
    lazy var customSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(memoryCapacity: 1000, diskCapacity: 10000, diskPath: "/")
        config.allowsCellularAccess = false
        config.httpAdditionalHeaders = ["Content-Type": "application/json; charset=UTF-8"]
        return URLSession(configuration: config, delegate: nil, delegateQueue: nil)
    }()
    
    private init(baseURL: URL) {
        self.baseURL = baseURL
    }
    
    func genericRequestToEndpoint<Model: Decodable>(endpoint: Endpoints, method: HTTPMethods, headers: [String: String]? = nil, body: Data? = nil, modelResponseType: Model.Type, success: @escaping (Model) -> Void, failure: @escaping (Error) -> Void) {
        let url = self.baseURL.appendingPathComponent(endpoint.rawValue)
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method.rawValue
        
        if let headers = headers {
            for (key, value) in headers {
                urlRequest.setValue(value, forHTTPHeaderField: key)
            }
        }
        
        if let body = body {
            urlRequest.httpBody = body
        }
        
        let task = defaultSession.dataTask(with: urlRequest) { (data, response, error) in
            guard error == nil else {
                failure(error!)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200..<206).contains(httpResponse.statusCode) || httpResponse.statusCode == 202 {
                    if httpResponse.statusCode == 202 {
                        let emptyDataResponse = Data("""
                            {
                                "message": "No data available",
                                "data": []
                            }
                            """.utf8)
                        
                        do {
                            let decoder = JSONDecoder()
                            let model = try decoder.decode(Model.self, from: emptyDataResponse)
                            success(model)
                        } catch {
                            failure(error)
                        }
                    } else if (200..<206).contains(httpResponse.statusCode) {
                        guard let responseData = data else {
                            failure(NSError(domain: "Response Data Error", code: 0, userInfo: nil))
                            return
                        }
                        
                        do {
                            let decoder = JSONDecoder()
                            let model = try decoder.decode(Model.self, from: responseData)
                            success(model)
                        } catch {
                            failure(error)
                        }
                    } else {
                        failure(NSError(domain: "Unknown HTTP Response", code: httpResponse.statusCode, userInfo: nil))
                    }
                } else {
                    failure(NSError(domain: "HTTP Response Error", code: httpResponse.statusCode, userInfo: nil))
                }
            } else {
                failure(NSError(domain: "Invalid HTTP Response", code: 0, userInfo: nil))
            }
        }
        
        task.resume()
    }
}

enum DataType {
    case verseOfTheDay
    case todaysDevotional
}

extension NetworkManager {
    
    static var verseOfTheDay: [String: Any]?
    static var todaysDevotional: [String: Any]?
    
    private static var votdSelector: Selector?
    private static var votdTarget: AnyObject?
    
    private static var tdSelector: Selector?
    private static var tdTarget: AnyObject?
    
    static func load() {
       Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { (timer) in
            print(self.verseOfTheDay == nil)
            if self.verseOfTheDay == nil {
                self.fetchVerseOfTheDay(regionCode: "en")
            } else {
                print("timer for verse of the day invalidated")
                timer.invalidate()
            }
        }
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { (timer) in
            if self.todaysDevotional == nil {
                self.fetchTodaysDevotional()
            } else {
                print("timer for today's devotional invalidated")
                timer.invalidate()
            }
        }
    }
    
    static func register(target: AnyObject, selector: Selector, dataType: DataType) {
        if dataType == .verseOfTheDay {
            self.votdTarget = target
            self.votdSelector = selector
        } else if dataType == .todaysDevotional {
            self.tdTarget = target
            self.tdSelector = selector
        }
    }
    
    static func fetchTodaysDevotional() {
        guard let url = URL.init(string: "https://raw.githubusercontent.com/pierrebeasley/HolyBibleData/master/TodaysDevotional.txt"), let source = try? String.init(contentsOf: url) else {
            self.todaysDevotional = nil
            return
        }
        let components = source.components(separatedBy: "]]]]]")
        let content = components[0]
        let title = components[1]
        let author = components[2]
        let aboutAuthor = components[3]
        let citation = components[4]
        self.todaysDevotional = [:]
        self.todaysDevotional?["title HTML"] = title
        self.todaysDevotional?["content HTML"] = content
        self.todaysDevotional?["author HTML"] = author
        self.todaysDevotional?["about author HTML"] = aboutAuthor
        self.todaysDevotional?["citation HTML"] = citation
        self.todaysDevotional?["date"] = Date.init()
        if let target = self.tdTarget, let selector = self.tdSelector {
            _ = target.perform(selector, with: self.todaysDevotional!)
        }
    }
    
    static func fetchVerseOfTheDay(regionCode: String) {
        let dateFormatter = DateFormatter.init()
        dateFormatter.dateFormat = "dd_MM_yyyy"
        //print("https://raw.githubusercontent.com/pierrebeasley/HolyBibleData/master/\(regionCode)\(dateFormatter.string(from: Date.init())).txt")
        guard let url = URL.init(string: "https://raw.githubusercontent.com/pierrebeasley/HolyBibleData/master/\(regionCode)\(dateFormatter.string(from: Date.init())).txt"), let source = try? String.init(contentsOf: url) else {
            self.verseOfTheDay = nil
            return
        }
        var verseString: String!
        var thoughts: String!
        var prayer: String!
        let keys = source.components(separatedBy: "\n")
        for key in keys {
            if key.starts(with: "VERSE: ") {
                verseString = key.components(separatedBy: "VERSE: ")[1]
            } else if key.starts(with: "THOUGHTS: ") {
                thoughts = key.components(separatedBy: "THOUGHTS: ")[1]
            } else if key.starts(with: "PRAYER: ") {
                prayer = key.components(separatedBy: "PRAYER: ")[1]
            }
        }
        let verseComponents = verseString.components(separatedBy: " ")
        let book = verseComponents[0]
        var chapter = 0
        var verseN = 0
        if verseComponents[1].contains(":") {
            var numbersComponents = verseComponents[1].components(separatedBy: ":")
            chapter = Int(numbersComponents[0])!
            if numbersComponents[1].contains("-") {
                numbersComponents = numbersComponents[1].components(separatedBy: "-")
                verseN = Int(numbersComponents[0])!
            } else {
                verseN = Int(numbersComponents[1])!
            }
        } else {
            chapter = Int(verseComponents[1]) ?? 0
        }
        let verseTag = UMHVerseTag.init(book: book, chapter: chapter, verseNumber: verseN)
        let imageName = "VerseOfTheDayImage\(dateFormatter.string(from: Date.init())).jpg"
        let imageDownloadPath = "https://raw.githubusercontent.com/pierrebeasley/VerseOfTheDay/master/" + imageName
        guard let imageURL = URL.init(string: imageDownloadPath) else {
            self.verseOfTheDay = nil
            return
        }
        self.verseOfTheDay = [:]
        self.verseOfTheDay?["tag"] = verseTag
        self.verseOfTheDay?["thoughts"] = thoughts
        self.verseOfTheDay?["prayer"] = prayer
        self.verseOfTheDay?["image URL"] = imageURL
        if let target = self.votdTarget, let selector = self.votdSelector {
            _ = target.perform(selector, with: self.verseOfTheDay!)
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
