//
//  TokenResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/04/24.
//

import Foundation

struct TokenResponse: Codable {
    
    let authorization: String?
    let generatedAt: String?

    enum CodingKeys: String, CodingKey {
        case authorization = "Authorization"
        case generatedAt
    }
}
