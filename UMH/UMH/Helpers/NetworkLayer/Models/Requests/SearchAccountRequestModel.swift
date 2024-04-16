//
//  SearchAccountRequestModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 16/04/24.
//

import Foundation

struct SearchAccountRequestModel: Codable {
    let email, phone, name: String
    let collections: [String]
}
