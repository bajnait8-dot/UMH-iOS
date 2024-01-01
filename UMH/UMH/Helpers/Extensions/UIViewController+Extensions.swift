//
//  UIViewController+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Foundation

extension UIViewController {
    class var className: String {
        return String(describing: Self.self)
    }
}
