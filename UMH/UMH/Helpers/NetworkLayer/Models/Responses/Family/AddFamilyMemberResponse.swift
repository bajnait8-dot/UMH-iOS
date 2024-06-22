//
//  AddFamilyMemberResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 15/06/24.
//

import Foundation

struct AddFamilyMemberResponse: Codable {
    
    let message: String
    let informationMember: [InformationMember]

    enum CodingKeys: String, CodingKey {
        case message
        case informationMember = "InformationMember"
    }
}

struct InformationMember: Codable {
    let memberID: String
}
