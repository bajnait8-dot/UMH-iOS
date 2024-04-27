//
//  DestinationsModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/04/24.
//

import Foundation

struct DestinationsModel: Codable {
    
    var destinationsNames: [String]?
    
    enum CodingKeys: String, CodingKey {
        case destinationsNames = "DestinationsNames"
    }
}
