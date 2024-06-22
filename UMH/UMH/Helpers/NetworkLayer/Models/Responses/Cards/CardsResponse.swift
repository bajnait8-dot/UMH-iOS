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
    let cardFileURL: String?
    let cardID, cardType, cardFamiliar, cardTitle: String?
    let dateAdded: String?
}
