//
//  SearchAccountModelResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 16/04/24.
//

import Foundation

struct SearchAccountModelResponse: Codable {
    let message: String?
    let results: [SearchAccountModelResponseResult]?
}

struct SearchAccountModelResponseResult: Codable {
    let password: String?
    let pin: Int?
    let registrationDateAndTime: RegistrationDateAndTime?
    let pushTokenAPN: String?
    let generatedByAPI: Bool?
    let platform, phone, name, email: String?
    let id, collection: String?

    enum CodingKeys: String, CodingKey {
        case password, pin, registrationDateAndTime, pushTokenAPN
        case generatedByAPI = "generatedByApi"
        case platform, phone, name, email, id, collection
    }
}

struct RegistrationDateAndTime: Codable {
    
    let seconds, nanoseconds: Int?

    enum CodingKeys: String, CodingKey {
        case seconds = "_seconds"
        case nanoseconds = "_nanoseconds"
    }
}
