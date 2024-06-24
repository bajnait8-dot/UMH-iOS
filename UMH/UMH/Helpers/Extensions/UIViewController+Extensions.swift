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
    
    private struct LoaderViewHolder {
        static var loaderView: UIView?
    }
    
    private var loaderView: UIView? {
        get {
            return LoaderViewHolder.loaderView
        }
        set {
            LoaderViewHolder.loaderView = newValue
        }
    }
    
    func setupLoaderView() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView?.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView!.center
        activityIndicator.startAnimating()
        loaderView?.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView!)
        loaderView?.isHidden = true
    }
    
    func showLoader() {
        loaderView?.isHidden = false
    }
    
    func hideLoader() {
        loaderView?.isHidden = true
    }
    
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
        DispatchQueue.main.async {
            self.navigationController?.isNavigationBarHidden = isNavigationBarHidden
            self.navigationItem.setHidesBackButton(hidesBackButton, animated: false)
            self.navigationController?.navigationBar.backItem?.title = ""
            self.navigationController?.navigationBar.tintColor = UIColor.clear
        }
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
    
    func showSimpleErrorAlert(title: String, message: String, buttonTitle: String,  okActionHandler: ((UIAlertAction) -> Void)? = nil) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: buttonTitle, style: .default, handler: okActionHandler)
        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }
    
    func showConfirmationAlert(title: String, message: String, confirmButtonTitle: String = "Confirmar", cancelButtonTitle: String = "Cancelar", confirmActionHandler: (() -> Void)? = nil, cancelAction: (() -> Void)? = nil) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let confirmAction = UIAlertAction(title: confirmButtonTitle, style: .default) { _ in
            confirmActionHandler?()
        }
        alertController.addAction(confirmAction)
        let cancelAction = UIAlertAction(title: cancelButtonTitle, style: .cancel) { _ in
            cancelAction?()
        }
        alertController.addAction(cancelAction)
        present(alertController, animated: true, completion: nil)
    }
}
