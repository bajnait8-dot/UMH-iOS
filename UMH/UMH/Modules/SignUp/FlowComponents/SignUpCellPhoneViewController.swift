//
//  SignUpCellPhoneViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 02/01/24.
//

import UIKit

class SignUpCellPhoneViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var model: SignUpViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let phone = textField.text else {
            return
        }
        
        if phone.isValidPhoneNumber() {
            self.model.saveDataToModelAndUserDefaults(value: phone, forKey: .phoneNumber, completion: { _ in
                self.navigationController?.pushViewController(ViewControllerFactory.signUpVerificationCode(phoneNumber: phone), animated: true)
            })
        } else {
            showSimpleErrorAlert(message: NSLocalizedString("alertPhoneNumberAreNotCorrect", comment: ""))
        }
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpCellPhoneViewController {
    private func setupUI() {
        textField.delegate = self
        continueButton.isEnabled = false
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .phonePad
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        superiorLabel.text = NSLocalizedString("signUpphoneEnterPhone", comment: "").localized
        textField.placeholder = NSLocalizedString("signUpphonePlaceHolder", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: "").localized, for: .normal)
        continueButton.setTitleColor(.white, for: .disabled)
        
        // Initial state
        continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        continueButton.setTitleColor(UIColor.gray, for: .disabled)
        continueButton.setTitleColor(UIColor.white, for: .normal)
        continueButton.isEnabled = false
    }
    
    private func validatePhoneNumber() {
        if let phoneNumber = textField.text {
            let isUSANumber = phoneNumber.hasPrefix("+1") && phoneNumber.count == 11
            let isMexicoNumber = phoneNumber.hasPrefix("+52") && phoneNumber.count == 12
            
            if isUSANumber || isMexicoNumber {
                continueButton.isEnabled = true
                continueButton.backgroundColor = UIColor(named: "UMHMidnightBlue")
            } else {
                continueButton.isEnabled = false
                continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
            }
        } else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        }
    }
}

extension SignUpCellPhoneViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        validatePhoneNumber()
        return true
    }
}
