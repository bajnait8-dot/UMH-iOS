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
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var model: SignUpViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addDoneButtonToKeyboard()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let phone = textField.text else {
            return
        }
        
        if phone.count == 10 && phone.isValidPhoneNumber() {
            let formattedPhone = "+1" + phone
            self.model.saveDataToModelAndUserDefaults(value: formattedPhone, forKey: .phoneNumber, completion: { _ in
                self.navigationController?.pushViewController(ViewControllerFactory.signUpPasswordVerification(), animated: true)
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
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard)))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .phonePad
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
    
    @objc override func dismissKeyboard() {
        view.endEditing(true)
//        validatePhoneNumber()
    }
    
    private func validatePhoneNumber() {
        if let phoneNumber = textField.text {
            let cleanedNumber = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
            
            let isValidUSANumber = cleanedNumber.count == 10 && cleanedNumber.range(of: "^[0-9]{10}$", options: .regularExpression) != nil
            
            if isValidUSANumber {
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
    
    private func addDoneButtonToKeyboard() {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonAction))
        
        toolbar.setItems([flexSpace, doneButton], animated: false)
        textField.inputAccessoryView = toolbar
    }
    
    @objc private func doneButtonAction() {
        view.endEditing(true)
//        validatePhoneNumber()
    }
}

extension SignUpCellPhoneViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Get the current text, including the change about to be made
        let currentText = (textField.text ?? "") as NSString
        let updatedText = currentText.replacingCharacters(in: range, with: string)
        
        // Check if the updated text exceeds 10 characters
        if updatedText.count > 10 {
            return false
        }
        
        // Optional: Uncomment this if you want to validate phone number on each character change
//        validatePhoneNumber()
        dismissKeyboard()
        
        return true
    }
}
