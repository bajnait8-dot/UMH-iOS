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
    
    let birthDay: String?
    let generatedByAPI: GeneratedByAPI?
    let platform: String?
    let photoURL: String?
    let uid, password: String?
    let isBiometricActive: Bool?
    let pushTokenAPN, state, email, socialSecurityNumber: String?
    let name, pin, phone, id: String?
    let collection: String?

    enum CodingKeys: String, CodingKey {
        case birthDay
        case generatedByAPI = "generatedByApi"
        case platform, photoURL, uid, password, isBiometricActive, pushTokenAPN, state, email, socialSecurityNumber, name, pin, phone, id, collection
    }
}

enum GeneratedByAPI: Codable {
    case bool(Bool)
    case string(String)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let x = try? container.decode(Bool.self) {
            self = .bool(x)
            return
        }
        if let x = try? container.decode(String.self) {
            self = .string(x)
            return
        }
        throw DecodingError.typeMismatch(GeneratedByAPI.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Wrong type for GeneratedByAPI"))
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .bool(let x):
            try container.encode(x)
        case .string(let x):
            try container.encode(x)
        }
    }
}
