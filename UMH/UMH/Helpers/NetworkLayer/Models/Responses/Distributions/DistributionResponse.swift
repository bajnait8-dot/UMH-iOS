//
//  DistributionResponse.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/06/24.
//

import Foundation

struct DistributionResponse: Codable {
    
    let data: [DistributionResponseData]
    
}

struct DistributionResponseData: Codable {
    
    let distributionTo, distributionAmmount, distributionID, distributionReason: String?
    let dateAdded: String?
    
}
