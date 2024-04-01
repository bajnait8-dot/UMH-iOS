//
//  TokenResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/04/24.
//

import Foundation

struct TokenResponse: Codable {
    
    let bearerToken: String
    
    enum CodingKeys: String, CodingKey {
        case bearerToken = "BearerToken"
    }
}
