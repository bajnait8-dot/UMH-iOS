//
//  StatesModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 17/05/24.
//

import Foundation

struct StatesModel: Codable {
    
    var unitedStates: [String]?
    
    enum CodingKeys: String, CodingKey {
        case unitedStates = "unitedStates"
    }
}
