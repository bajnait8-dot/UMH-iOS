//
//  OfflineUserDataModel.swift
//  UMH
//
//  Created by Daniel Vázquez on 14/02/24.
//

import Foundation

struct OfflineUserDataModel {
    var offlinePIN: Int64
}

extension OfflineUserDataModel: CoreDataSynchronizable {
    func updateEntity(_ entity: OfflineData) {
        entity.offlinePIN = offlinePIN
     }
}
