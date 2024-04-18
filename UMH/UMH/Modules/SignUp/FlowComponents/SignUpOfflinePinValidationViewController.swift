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
    }
    
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let pinString = textField.text,
              let verificationPinString = verificationCodeTextField.text,
              let pin = Int(pinString),
              let verificationPin = Int(verificationPinString),
              pin == verificationPin
        else {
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
        textField.delegate = self
        verificationCodeTextField.delegate = self
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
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
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }
}

extension SignUpOfflinePinValidationViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        return newText.count <= 4
    }
}
