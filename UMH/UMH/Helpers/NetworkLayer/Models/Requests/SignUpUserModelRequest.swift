//
//  SignUpUserModelRequest.swift
//  UMH
//
//  Created by Daniel Vázquez on 17/04/24.
//

import Foundation

struct SignUpUserModelRequest: Codable {
    let name, phone, email, password: String
    let pin: Int
    let pushTokenAPN, platform: String
}
