//
//  OfflineUserDataModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 14/02/24.
//

import Foundation

struct OfflineUserDataModel {
    var email: String
    var offlinePin: String
    var phone: String
}

extension OfflineUserDataModel: CoreDataSynchronizable {
    func updateEntity(_ entity: OfflineUserData) {
        entity.email = email
        entity.offlinePin = offlinePin
        entity.phone = phone
     }
}
