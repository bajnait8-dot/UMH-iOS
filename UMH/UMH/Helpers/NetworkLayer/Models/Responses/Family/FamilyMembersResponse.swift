//
//  FamilyMembersResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 14/06/24.
//

import Foundation

struct FamilyMembersResponse: Codable {
    
    let data: [FamilyMembersResponseData]
    
}

struct FamilyMembersResponseData: Codable {
    let birthPlaceID, gender: Int?
    let partnerOf, childOf, description, parentOf: String?
    let osisRef, dateAdded, alsoCalled, phone: String?
    let birthYear, deathYear: Int?
    let name: String?
    let id: Int?
    let writerOf, relationship: String?
    let deathPlaceID: Int?
    let email, memberID, imageUrl, knows: String?
}
