//
//  DestinationCardModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/04/24.
//

import Foundation

struct CardsTypesModel: Codable {
    
    var cardsTypesLists: [String]?
    
    enum CodingKeys: String, CodingKey {
        case cardsTypesLists = "CardsTypesList"
    }
}
