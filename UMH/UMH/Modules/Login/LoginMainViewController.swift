//
//  LoginMainViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 05/02/24.
//

import UIKit

class LoginMainViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var enterYourMail: UILabel!
    @IBOutlet weak var mailTextField: UITextField!
    @IBOutlet weak var passwordLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var resetPassword: UIButton!
    @IBOutlet weak var login: UIButton!
    @IBOutlet weak var back: UIButton!
    
    var model: LoginViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func resetPasswordAction(_ sender: Any) {
        if let email = mailTextField.text {
            if email.isValidEmail() {
                model.firebaseManager.resetPassword(with: email) { success, error in
                    if let error = error {
                        self.showAlert(title: NSLocalizedString("loginResetPasswordAlertErrorOnResetTitle", comment: ""), message: error.localizedDescription, actionTitle: NSLocalizedString("loginResetPasswordAlertErrorOnResetButtonTitle", comment: ""))
                    } else {
                        self.showAlert(title: NSLocalizedString("loginResetPasswordAlertSuccessOnresetPasswordTitle", comment: ""), message: NSLocalizedString("loginResetPasswordAlertSuccessOnresetPasswordMessage", comment: ""), actionTitle: NSLocalizedString("loginResetPasswordAlertSuccessOnresetPasswordButtonTitle", comment: ""))
                    }
                }
            } else {
                self.showAlert(title: NSLocalizedString("loginResetPasswordAlertNoValidEmailTitle", comment: ""), message: NSLocalizedString("loginResetPasswordNovalidEmailMessage", comment: ""), actionTitle: NSLocalizedString("loginResetPasswordNovalidEmailButtonTitle", comment: ""))
            }
        } else {
            self.showAlert(title: NSLocalizedString("loginResetPasswordNoEmailAlertTItle", comment: ""), message: NSLocalizedString("loginResetPasswordNoEmailAlertMessage", comment: ""), actionTitle: NSLocalizedString("loginResetPasswordNoEmailAlertButtonTitle", comment: ""))
        }
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension LoginMainViewController {
    private func setupUI() {
        isButtonEnabled(login, isEnabled: false)
        mailTextField.addTarget(self, action: #selector(emailTextFieldDidChange(_:)), for: .editingChanged)
        passwordTextField.addTarget(self, action: #selector(passwordTextFieldDidChange(_:)), for: .editingChanged)
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        login.layer.cornerRadius = 20
        enterYourMail.text = NSLocalizedString("loginEnterYourMail", comment: "")
        mailTextField.placeholder = NSLocalizedString("loginEmailPlaceHolder", comment: "")
        passwordLabel.text = NSLocalizedString("loginEnterYourPassword", comment: "")
        passwordTextField.placeholder = NSLocalizedString("loginPasswordPlaceholder", comment: "")
        resetPassword.setTitle(NSLocalizedString("loginForgotMyPassword", comment: ""), for: .normal)
        login.setTitle(NSLocalizedString("loginLoginButton", comment: ""), for: .normal)
        back.setTitle(NSLocalizedString("loginBackButton", comment: ""), for: .normal)
    }
    
    private func showAlert(title: String, message: String, actionTitle: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: actionTitle, style: .default, handler: {(action: UIAlertAction) in
            self.dismiss(animated: true)
        }))
        
        let separatorView = UIView(frame: CGRect(x: 0, y: 0, width: alert.view.frame.size.width, height: 0.5))
        separatorView.backgroundColor = .gray
        alert.view.addSubview(separatorView)
        self.present(alert, animated: true, completion: nil)
    }
    
    private func loginUser() {
        guard let email = mailTextField.text else { return }
        guard let password = passwordTextField.text else { return }
        model.firebaseManager.loginUserIntoFirebase(email: email, password: password) { success, error in
            if let error = error {
                self.showAlert(title: NSLocalizedString("loginErrorTitle", comment: ""), message: error.localizedDescription, actionTitle: NSLocalizedString("loginErrorButtonTitle", comment: ""))
            }
            if success {
                self.model.credentialsManager.userEmail = email
                self.model.credentialsManager.userPassword = password
                self.model?.credentialsManager.userComesFromSignUp = false
                self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
            }
        }
    }
    
    private func isButtonEnabled(_ button: UIButton, isEnabled: Bool) {
        if isEnabled {
            button.isEnabled = true
            button.backgroundColor = UIColor(named: "UMHMidnightBlue")
            button.addTarget(nil, action: #selector(buttonAction), for: .touchUpInside)
        } else {
            button.isEnabled = false
            button.backgroundColor = UIColor(named: "UMHSkyBlue")
            button.removeTarget(nil, action: nil, for: .allEvents)
        }
    }
    
    @objc func emailTextFieldDidChange(_ textField: UITextField) {
        if let email = textField.text, email.isValidEmail(), let password = passwordTextField.text, !password.isEmpty {
            isButtonEnabled(login, isEnabled: true)
        } else {
            isButtonEnabled(login, isEnabled: false)
        }
    }
    
    @objc func passwordTextFieldDidChange(_ textField: UITextField) {
        if let email = mailTextField.text, email.isValidEmail(), let password = textField.text, !password.isEmpty {
            isButtonEnabled(login, isEnabled: true)
        } else {
            isButtonEnabled(login, isEnabled: false)
        }
    }
    
    @objc func buttonAction() {
        loginUser()
    }
}
