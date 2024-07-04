//
//  UserSettings.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/07/24.
//

import Foundation

class UserSettings {
    
}

extension UserSettings {
    class func saveStorageMetadata(metadata: Int64?, forKey key: String?) {
        guard let metadata = metadata else { return }
        guard let key = key else { return }
        UserDefaults.standard.set(metadata, forKey: key)
    }

    class func getStorageMetadata(forKey key: String?) -> Int64? {
        guard let key = key else { return nil }
        let metadata = UserDefaults.standard.object(forKey: key)
        return metadata as? Int64
    }
}
