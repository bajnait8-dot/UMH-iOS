//
//  StatisticsResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/08/24.
//

import Foundation

struct StatisticsResponse: Codable {
    let data: StatisticsResponseData?
}

struct StatisticsResponseData: Codable {
    
    let letters, contacts, family, notes, gifts: Int?

    enum CodingKeys: String, CodingKey {
        case letters = "Letters"
        case contacts = "Contacts"
        case family = "Family"
        case gifts = "Gifts"
        case notes = "Notes"
    }
}
