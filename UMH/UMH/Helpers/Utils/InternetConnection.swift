//
//  InternetConnection.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import Foundation
import Reachability

public class InternetConnection {
    static func isReachable() -> Bool {
        if let reachability = try? Reachability() {
            if reachability.connection != .unavailable {
                return true
            }
        }
        return false
    }
}
