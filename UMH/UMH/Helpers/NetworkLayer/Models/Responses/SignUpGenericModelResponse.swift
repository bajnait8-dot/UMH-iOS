//
//  SignUpGenericModelResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 21/05/24.
//

import Foundation

struct SignUpGenericModelResponse: Codable {
    
    let uid: String?
    
    enum CodingKeys: String, CodingKey {
        case uid = "uid"
    }
}
