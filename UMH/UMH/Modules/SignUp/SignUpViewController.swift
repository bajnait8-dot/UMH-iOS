//
//  SignUpViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 02/01/24.
//

import UIKit

class SignUpViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var textFieldHeight: NSLayoutConstraint!
    @IBOutlet weak var labelMail: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var model: SignUpViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        if let email = textField.text, email.isValidEmail() {
            UserDefaults.standard.set(email, forKey: Constants.UserDefaultsKeys.TemporarySignUpUpKeys.signUpEmail)
            model.saveDataToModelAndUserDefaults(value: email, forKey: .email) { _ in
                
            }
            let vc = ViewControllerFactory.signUpPhone
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        validateEmailAndContinue()
    }
}

extension SignUpViewController {
    private func setupUI() {
        textField.delegate = self
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .emailAddress
        textFieldHeight.constant = 50
        continueButton.layer.cornerRadius = 20
        labelMail.text = NSLocalizedString("signUpmailEnterMail", comment: "").localized
        textField.placeholder = NSLocalizedString("signUpmailPlaceHolder", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        continueButton.setTitleColor(.white, for: .disabled)
        backButton.setTitle(NSLocalizedString("backButton", comment: "").localized, for: .normal)
        
        // Initial state
        continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        continueButton.setTitleColor(UIColor.gray, for: .disabled)
        continueButton.setTitleColor(UIColor.white, for: .normal)
        continueButton.isEnabled = false
    }
    
    private func validateEmailAndContinue() {
        if let email = textField.text, email.isValidEmail() {
            continueButton.isEnabled = true
            continueButton.backgroundColor = UIColor(named: "UMHMidnightBlue")
        } else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        }
    }
}

extension SignUpViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let updatedText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
        validateEmailAndContinue()
        return true
    }
}
