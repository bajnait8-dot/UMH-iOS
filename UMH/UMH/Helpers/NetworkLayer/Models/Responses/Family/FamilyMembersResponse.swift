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
    let phone, name, relationship, email: String?
    let dateAdded, memberID: String?
}
