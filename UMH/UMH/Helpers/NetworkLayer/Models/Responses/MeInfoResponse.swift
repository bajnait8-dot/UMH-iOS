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
    let platform: String?
    let uid: String?
    let birthDay: String?
    let photoURL: String?
    let isBiometricActive: Bool?
    let pushTokenAPN: String?
    let password: String?
    let phone: String?
    let socialSecurityNumber: String?
    let generatedByApi: String?
    let name: String?
    let state: String?
    let email: String?
    let insurancePolicy: String?
    let will: String?
}
