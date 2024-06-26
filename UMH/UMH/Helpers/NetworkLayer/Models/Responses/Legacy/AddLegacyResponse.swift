//
//  AddLegacyResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/06/24.
//

import Foundation

struct AddLegacyResponse: Codable {
    let message: String?
    let data: [AddLegacyResponseData]?
}

struct AddLegacyResponseData: Codable {
    let legacyID: String?
}
