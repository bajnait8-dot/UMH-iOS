//
//  FamilyTreeResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 09/09/24.
//

import Foundation

struct FamilyTreeResponse: Codable {
    let data: [FamilyTreeResponseData]?
}

struct FamilyTreeResponseData: Codable {
    let id: Int?
    let name: String?
    let gender: Int?
    let description, osisRef: String?
    let birthYear, deathYear, birthPlaceID, deathPlaceID: Int?
    let alsoCalled, writerOf, parentOf, partnerOf: String?
    let childOf, knows, phone, email: String?
    let relationship, dateAdded, memberID: String?
}
