//
//  MeInfoResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 11/06/24.
//

import Foundation

struct MeInfoResponse: Codable {
    
    let data: [MeInfoResponseData]
    
}

struct MeInfoResponseData: Codable {
    
    let birthDay: String?
    let generatedByAPI: Bool?
    let platform: String?
    let photoURL: String?
    let phone, socialSecurityNumber, will, name, state: String?
    let email: String?
    let pushTokenAPN: String?
    
    enum CodingKeys: String, CodingKey {
        case birthDay
        case generatedByAPI = "generatedByApi"
        case platform, photoURL, phone, will, socialSecurityNumber, name, state, email, pushTokenAPN
    }
}
