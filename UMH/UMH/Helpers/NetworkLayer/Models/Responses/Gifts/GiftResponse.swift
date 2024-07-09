//
//  GiftResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import Foundation

struct GiftResponse: Codable {
    
    let data: [GiftResponseData]
    
}

struct GiftResponseData: Codable {
    let giftFileURL, giftID, lovedPersonToGift, giftType: String?
    let giftDescription, dateAdded: String?
}
