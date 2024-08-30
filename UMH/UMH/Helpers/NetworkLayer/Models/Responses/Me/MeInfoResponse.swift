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
    
    let birthDay, platform: String?
    let photoURL: String?
    let uid, password: String?
    let isBiometricActive: Bool?
    let state, email, socialSecurityNumber, name: String?
    let pin, phone: String?
    
}
