//
//  UIApplication+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 02/01/24.
//

import UIKit

extension UIApplication {
    var keyWindowInConnectedScenes: UIWindow? {
        let windowScenes: [UIWindowScene] = connectedScenes.compactMap({ $0 as? UIWindowScene })
        let windows: [UIWindow] = windowScenes.flatMap({ $0.windows })
        return windows.first(where: { $0.isKeyWindow })
    }
    
}
