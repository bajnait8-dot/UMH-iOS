//
//  SignUpPasswordVerificationViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class SignUpPasswordVerificationViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var verificationCodeLabel: UILabel!
    @IBOutlet weak var passwordVerificationTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var termnsLabel: UILabel!
    
    var model: SignUpViewModel!
    
    private let checkColor = UIColor(named: "#1B1B3A") ?? .black
    private var isCheckBoxChecked = false {
        didSet {
            updateCheckBoxAppearance()
            updateContinueButtonState()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let password = passwordTextField.text,
              let confirmPassword = passwordVerificationTextField.text,
              password == confirmPassword else {
            return
        }
        guard let temporaryMail = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.TemporarySignUpUpKeys.signUpEmail) else { return }
        model.firebaseManager.registerUser(email: temporaryMail, password: password, completion: { success, error in
            if success {
                self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
            }
        })
    }
    
    @IBAction func checkBoxAction(_ sender: Any) {
        isCheckBoxChecked.toggle()
    }
}

extension SignUpPasswordVerificationViewController {
    private func setupUI() {
        continueButton.isEnabled = isCheckBoxChecked
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        passwordTextField.layer.cornerRadius = 25
        passwordTextField.layer.masksToBounds = true
        continueButton.layer.cornerRadius = 20
        passwordTextField.isSecureTextEntry = true
        passwordVerificationTextField.isSecureTextEntry = true
        checkBoxButton.layer.borderColor = UIColor(named: "#1B1B3A")?.cgColor
        checkBoxButton.layer.borderWidth = 2.0
        checkBoxButton.layer.cornerRadius = 6.0
        checkBoxButton.layer.masksToBounds = true
        termnsLabel.text = NSLocalizedString("signUpTerms", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        superiorLabel.text = NSLocalizedString("signUpCreatePassword", comment: "").localized
        verificationCodeLabel.text = NSLocalizedString("signUpCreatePasswordConfirm", comment: "").localized
        continueButton.setTitleColor(.white, for: .disabled)
        passwordTextField.isUserInteractionEnabled = true
        passwordVerificationTextField.isUserInteractionEnabled = true
    }
    
    private func updateCheckBoxAppearance() {
        if isCheckBoxChecked {
            checkBoxButton.backgroundColor = checkColor
        } else {
            checkBoxButton.backgroundColor = UIColor.clear
        }
    }
    
    private func updateContinueButtonState() {
        continueButton.isEnabled = isCheckBoxChecked
    }
}
