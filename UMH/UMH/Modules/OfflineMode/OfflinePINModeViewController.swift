//
//  OfflinePINModeViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class OfflinePINModeViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var textFieldHeightConstraint: NSLayoutConstraint!
    
    private let localSecurityManager = LocalSecurityManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func backAction(_ sender: Any) {
        tryToReconnectToInternet()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        validateOfflinePin()
    }
}

extension OfflinePINModeViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.delegate = self
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .phonePad
        textFieldHeightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
    }
    
    private func tryToReconnectToInternet() {
        if InternetConnection.isReachable() {
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    private func validateOfflinePin() {
        if ((textField.text?.isEmpty) == nil) {
            guard let enteredPin = textField.text else { return }
            if localSecurityManager.verifyPIN(enteredPin) {
                self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar, animated: true)
            }
        }
    }
}

extension OfflinePINModeViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        return newText.count <= 4
    }
}
