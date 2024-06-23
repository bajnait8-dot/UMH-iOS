//
//  CardsResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import Foundation

struct CardsResponse: Codable {
    
    let data: [CardsResponseData]
    
}

struct CardsResponseData: Codable {
    let cardMessage: String?
    let cardFileURL: String?
    let cardFamiliar, cardID, cardTitle, dateAdded: String?
}
