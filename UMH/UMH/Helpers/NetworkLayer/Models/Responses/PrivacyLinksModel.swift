//
//  OnboardingModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/05/24.
//

import Foundation

struct PrivacyLinksModel: Codable {
    
    var privacyURL: String?
    var termsAndConditionsURL: String?
    
    enum CodingKeys: String, CodingKey {
        case privacyURL = "PrivacyURL"
        case termsAndConditionsURL = "TermsAndConditionsURL"
    }
}
