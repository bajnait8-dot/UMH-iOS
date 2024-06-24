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
    let giftID, lovedPersonToGift, giftToReason: String?
    let giftLinkURL: String?
    let giftTypeDetailDescription, giftType, giftAccomplished, giftDescription: String?
    let dateAdded: String?
}
