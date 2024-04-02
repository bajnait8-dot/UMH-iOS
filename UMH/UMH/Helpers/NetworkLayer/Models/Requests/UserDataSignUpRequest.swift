//
//  UserDataSignUpRequest.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/04/24.
//

import Foundation

struct UserDataSignUpRequest: Codable {
    let name, phone, email, password: String?
    let pin: Int?
    let pushTokenAPN, platform: String?
}
