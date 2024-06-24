//
//  AddGiftResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import Foundation

struct AddGiftResponse: Codable {
    
    let message: String?
    let data: [AddGiftResponseData]?
    
}

struct AddGiftResponseData: Codable {
    let giftID: String?
}
