//
//  UserInformationModelResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/04/24.
//

import Foundation

struct UserInformationModelResponse: Codable {
    
    let password, phoneNumber: String?
    let generatedByAPI: Bool?
    let offlinePIN, email, platform, pin: String?
    let fcmToken, will, name, insurancePolicy: String?

    enum CodingKeys: String, CodingKey {
        case password, phoneNumber
        case generatedByAPI = "generatedByApi"
        case offlinePIN, email, platform, pin, fcmToken, will, name, insurancePolicy
    }
}
