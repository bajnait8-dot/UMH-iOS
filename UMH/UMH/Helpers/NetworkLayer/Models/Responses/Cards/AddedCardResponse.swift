//
//  AddedCardResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import Foundation

struct AddedCardResponse: Codable {
    let message: String
    let data: [AddedCardResponseData]
}

struct AddedCardResponseData: Codable {
    let cardID: String?
}
