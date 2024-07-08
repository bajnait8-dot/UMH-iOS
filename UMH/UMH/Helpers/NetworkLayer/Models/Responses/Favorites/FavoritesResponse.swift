//
//  FavoritesResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import Foundation

struct FavoritesResponse: Codable {
    
    let data: [FavoritesResponseData]
    
}

struct FavoritesResponseData: Codable {
    let favoriteID, favoriteCategory, favoriteTitle, favoriteURL, favoriteType: String?
    let favoriteNote: String?
    let dateAdded: String?
}
