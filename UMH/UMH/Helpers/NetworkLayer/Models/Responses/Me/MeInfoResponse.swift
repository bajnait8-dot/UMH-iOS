//
//  MeInfoResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 11/06/24.
//

import Foundation

struct MeInfoResponse: Codable {
    
    let data: [MeInfoResponseData]?
    
}

struct MeInfoResponseData: Codable {
    
    let birthDay, socialSecurityNumber, platform, uid: String?
    let photoURL: String?
    let password, pin, phone: String?
    let isBiometricActive: Bool?
    let name: String?
    let registrationDate: RegistrationDate?
    let state: String?
    let id: Int?
    let email: String?
    
}

struct RegistrationDate: Codable {
    
    let seconds, nanoseconds: Int?

    enum CodingKeys: String, CodingKey {
        case seconds = "_seconds"
        case nanoseconds = "_nanoseconds"
    }
}
