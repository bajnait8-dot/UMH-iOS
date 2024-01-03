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
    
    func configureNavigationBar(isNavigationBarHidden: Bool = false, hidesBackButton: Bool = false) {
         self.navigationController?.isNavigationBarHidden = isNavigationBarHidden
         self.navigationItem.setHidesBackButton(hidesBackButton, animated: false)
         self.navigationController?.navigationBar.backItem?.title = ""
         self.navigationController?.navigationBar.tintColor = UIColor.clear
     }
}
