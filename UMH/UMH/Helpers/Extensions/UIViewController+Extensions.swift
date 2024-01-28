//
//  UIViewController+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Foundation

protocol Navigatable {
    func configureNavigationBar(isNavigationBarHidden: Bool, hidesBackButton: Bool)
}

extension UIViewController: Navigatable {
    func hideKeyboardWhenTappedAround() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // Removing Back title
    open override func awakeAfter(using coder: NSCoder) -> Any? {
        navigationItem.backButtonDisplayMode = .minimal
        UIBarButtonItem.appearance().tintColor = UIColor(fromHex: "#4A4A4A")
        return super.awakeAfter(using: coder)
    }
    
    class var className: String {
        return String(describing: Self.self)
    }
    
    func configureNavigationBar(isNavigationBarHidden: Bool = false, hidesBackButton: Bool = false) {
        self.navigationController?.isNavigationBarHidden = isNavigationBarHidden
        
        // Check if this line of code works
        self.navigationController?.setNavigationBarHidden(isNavigationBarHidden, animated: false)
        self.navigationItem.setHidesBackButton(hidesBackButton, animated: false)
        self.navigationController?.navigationBar.backItem?.title = ""
        self.navigationController?.navigationBar.tintColor = UIColor.clear
    }
    
    func showActionableErrorModal(type: ErrorwhiteModalType, action: UMHErrorVoidAction?) {
        let modal = ViewControllerFactory.genericErrorWhiteModal(type: type)
        modal.mainAction = action
        modal.modalPresentationStyle = .overCurrentContext
        modal.modalTransitionStyle = .crossDissolve
        present(modal, animated: true)
    }
    
    func showActionableSuccessModal(type: SuccessWhiteModalType, action: UHMSuccessVoidAction?) {
        let modal = ViewControllerFactory.genericSuccessWhiteModal(type: type)
        modal.mainAction = action
        modal.modalPresentationStyle = .overCurrentContext
        modal.modalTransitionStyle = .crossDissolve
        present(modal, animated: true)
    }
    
    func showGenericWhiteModal(type: GenericWhiteModalType, action: UHMGenericVoidAction?) {
        let modal = ViewControllerFactory.genericWhiteModal(type: type)
        modal.mainAction = action
        modal.modalPresentationStyle = .overCurrentContext
        modal.modalTransitionStyle = .crossDissolve
        present(modal, animated: true)
    }
    
    func setCurrentBackButton(title: String) {
        guard let vcCount = self.navigationController?.viewControllers.count else {
            return
        }
        let priorVCPosition = vcCount - 2
        guard priorVCPosition >= 0 else {
            return
        }
        self.navigationController?.viewControllers[priorVCPosition].navigationItem.backBarButtonItem = UIBarButtonItem(title: title, style: .plain, target: self, action: nil)
    }
}
