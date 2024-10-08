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
    @IBOutlet weak var textField: UMHCustomTextField!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    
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
        textField.isPasswordField = true
        textField.delegate = self
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .phonePad
        continueButton.layer.cornerRadius = 20
        superiorLabel.text = NSLocalizedString("offlineModeEnterPINTitle", comment: "")
        textField.placeholder = NSLocalizedString("offlineModeEnterPINPlaceHolder", comment: "")
        backButton.setTitle(NSLocalizedString("offlineModeEnterPINBackAndTry", comment: ""), for: .normal)
        continueButton.setTitle(NSLocalizedString("offlineModeEnterPINStartOfflineModeButton", comment: ""), for: .normal)
    }
    
    private func tryToReconnectToInternet() {
        if InternetConnection.shared.connectionAvailable {
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    private func validateOfflinePin() {
        guard let enteredPinString = textField.text, let enteredPin = Int(enteredPinString) else {
            return
        }
        
        guard let savedPinString = localSecurityManager.readPIN(), let savedPin = Int(savedPinString) else {
            return
        }
        
        if enteredPin == savedPin {
            CredentialManager.shared.userComesFromSignUp = true
            CredentialManager.shared.userComesFromOfflineMode = true
            self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
        } else {
            showAlert(message: NSLocalizedString("wrongPin", comment: ""))
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }
}

extension OfflinePINModeViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        return newText.count <= 4
    }
}
