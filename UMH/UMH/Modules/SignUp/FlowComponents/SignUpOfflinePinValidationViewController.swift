//
//  SignUpOfflinePinValidationViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class SignUpOfflinePinValidationViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var verificationCodeLabel: UILabel!
    @IBOutlet weak var verificationCodeTextField: UITextField!
    @IBOutlet weak var verificationCodeHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var model: SignUpViewModel!
    private let coreDataManager = CoreDataManager.shared
    private let pinManager = LocalSecurityManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateContinueButtonState()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let pinString = textField.text, !pinString.isEmpty,
              let verificationPinString = verificationCodeTextField.text, !verificationPinString.isEmpty else {
            showAlert(message: NSLocalizedString("pinValidationCreationFailed", comment: ""))
            return
        }
        
        let savedPin = pinManager.savePIN(pinString)
        if savedPin {
            let attributes = ["offlinePin": pinString]
            self.model.saveDataToModelAndUserDefaults(value: pinString, forKey: .offlinePINAccess, completion: { _ in
                
            })
            coreDataManager.createObject(entityName: Constants.CoreDataKeys.offlineEntityName, attributes: attributes)
            self.navigationController?.pushViewController(ViewControllerFactory.signUpPasswordVerification(), animated: true)
        } else {
            showAlert(message: NSLocalizedString("pinCreationFailed", comment: ""))
        }
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpOfflinePinValidationViewController {
    private func setupUI() {
        continueButton.addTarget(self, action: #selector(continueButtonAction(_:)), for: .touchUpInside)
        textField.delegate = self
        verificationCodeTextField.delegate = self
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKey))
        view.addGestureRecognizer(tapGesture)
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .numberPad
        verificationCodeTextField.keyboardType = .numberPad
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        verificationCodeHeightConstraint.constant = 50
        textField.isSecureTextEntry = true
        verificationCodeTextField.isSecureTextEntry = true
        superiorLabel.text = NSLocalizedString("signUpCreatePin", comment: "").localized
        verificationCodeLabel.text = NSLocalizedString("signUpCreatePinConfirm", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: "").localized, for: .normal)
        
        // Initial state
        continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        continueButton.setTitleColor(UIColor.gray, for: .disabled)
        continueButton.setTitleColor(UIColor.white, for: .normal)
        continueButton.isEnabled = false
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }
    
    private func updateContinueButtonState() {
        guard let pin = textField.text, let verificationPin = verificationCodeTextField.text else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
            return
        }
        
        let pinRegex = #"^\d{4}$"#
        let pinTest = NSPredicate(format:"SELF MATCHES %@", pinRegex)
        
        if pinTest.evaluate(with: pin) && pinTest.evaluate(with: verificationPin) && pin == verificationPin {
            continueButton.isEnabled = true
            continueButton.backgroundColor = UIColor(named: "UMHMidnightBlue")
        } else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        }
    }
}

extension SignUpOfflinePinValidationViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let keyboardToolbar = UIToolbar()
        keyboardToolbar.sizeToFit()
        let flexBarButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneBarButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKey))
        keyboardToolbar.items = [flexBarButton, doneBarButton]
        textField.inputAccessoryView = keyboardToolbar
    }
}

extension SignUpOfflinePinValidationViewController {
    @objc func dismissKey() {
        view.endEditing(true)
        updateContinueButtonState()
    }
}
