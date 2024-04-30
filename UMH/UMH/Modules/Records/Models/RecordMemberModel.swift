//
//  RecordMemberModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 21/03/24.
//

import Foundation

struct RecordMemberModel: Codable {
    
    var emailMember: String?
    var phoneMember: String?
    var fullNameMember: String?
    var relationshipMember: String?
    
    enum CodingKeys: String, CodingKey {
        case emailMember = "EmailMember"
        case phoneMember = "PhoneMember"
        case fullNameMember = "FullNameMember"
        case relationshipMember = "RelationshipMember"
    }
}
