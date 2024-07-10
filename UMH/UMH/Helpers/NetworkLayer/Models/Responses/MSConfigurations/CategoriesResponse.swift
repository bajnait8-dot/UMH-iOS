//
//  CategoriesResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 09/07/24.
//

import Foundation

struct CategoriesResponse: Codable {
    let data: [CategoriesResponseData]?
}

struct CategoriesResponseData: Codable {
    let image: String?
    let category, id: String?
}
