//
//  ContactAddedResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import Foundation

struct ContactAddedResponse: Codable {
    let message: String
    let data: [ContactAddedResponseData]
}

struct ContactAddedResponseData: Codable {
    let contactID: String?
}
