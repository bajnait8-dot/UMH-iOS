//
//  ImportantContactsResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import Foundation

struct ImportantContactsResponse: Codable {
    
    let data: [ImportantContactsResponseData]
    
}

struct ImportantContactsResponseData: Codable {
    
    let contactID, dateAdded, contactEmail, contactName: String?
    let contactAddress, contactType, contactPhone: String?
    
}
