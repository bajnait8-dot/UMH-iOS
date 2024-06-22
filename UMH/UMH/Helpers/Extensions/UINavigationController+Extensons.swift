//
//  UINavigationController+Extensons.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/06/24.
//

import UIKit

extension UINavigationController {
    func transparentNavigationBar() {
        self.navigationBar.setBackgroundImage(UIImage(), for: .default)
        self.navigationBar.shadowImage = UIImage()
        self.navigationBar.isTranslucent = true
    }
}
