//
//  ResetPasswordViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/06/24.
//

import UIKit

class ResetPasswordViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var mailStack: UIStackView!
    @IBOutlet weak var mailLabel: UILabel!
    @IBOutlet weak var mailTextField: UMHCustomTextField!
    @IBOutlet weak var loginStack: UIStackView!
    @IBOutlet weak var continueOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var model: LoginViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        resetPassword()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ResetPasswordViewController {
    private func setupUI() {
        isButtonEnabled(continueOutlet, isEnabled: false)
        descriptionLabel.text = NSLocalizedString("resetPasswordLabel", comment: "")
        mailLabel.text = NSLocalizedString("signUpmailEnterMail", comment: "")
        mailTextField.placeholder = NSLocalizedString("signUpmailPlaceHolder", comment: "")
        continueOutlet.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        continueOutlet.layer.cornerRadius = 20
        descriptionLabel.textColor = UIColor(hex: "#464F66")
        mailTextField.autocapitalizationType = .none
        mailTextField.keyboardType = .emailAddress
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        mailTextField.addTarget(self, action: #selector(emailTextFieldDidChange(_:)), for: .editingChanged)
    }
    
    private func resetPassword() {
        if let email = mailTextField.text {
            if email.isValidEmail() {
                model.firebaseManager.resetPassword(with: email) { success, error in
                    if let error = error {
                        self.showAlert(title: NSLocalizedString("loginResetPasswordAlertErrorOnResetTitle", comment: ""), message: error.localizedDescription, actionTitle: NSLocalizedString("loginResetPasswordAlertErrorOnResetButtonTitle", comment: ""))
                    } else {
                        self.navigationController?.pushViewController(ViewControllerFactory.genericSuccessWhiteModal(type: .resetPasswordEmailSended, delegate: self), animated: true)
                    }
                }
            } else {
                self.showAlert(title: NSLocalizedString("loginResetPasswordAlertNoValidEmailTitle", comment: ""), message: NSLocalizedString("loginResetPasswordNovalidEmailMessage", comment: ""), actionTitle: NSLocalizedString("loginResetPasswordNovalidEmailButtonTitle", comment: ""))
            }
        } else {
            self.showAlert(title: NSLocalizedString("loginResetPasswordNoEmailAlertTItle", comment: ""), message: NSLocalizedString("loginResetPasswordNoEmailAlertMessage", comment: ""), actionTitle: NSLocalizedString("loginResetPasswordNoEmailAlertButtonTitle", comment: ""))
        }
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
    
    private func isButtonEnabled(_ button: UIButton, isEnabled: Bool) {
        if isEnabled {
            button.isEnabled = true
            button.backgroundColor = UIColor(named: "UMHMidnightBlue")
            button.setTitleColor(UIColor(named: "UMHWhiteColor"), for: .normal)
            button.addTarget(nil, action: #selector(buttonAction), for: .touchUpInside)
        } else {
            button.isEnabled = false
            button.backgroundColor = UIColor(named: "UMHSkyBlue")
            button.setTitleColor(UIColor(named: "UMHMidnightBlue"), for: .normal)
            button.removeTarget(nil, action: nil, for: .allEvents)
        }
    }
    
    @objc func emailTextFieldDidChange(_ textField: UITextField) {
        if let email = textField.text, email.isValidEmail() {
            isButtonEnabled(continueOutlet, isEnabled: true)
        } else {
            isButtonEnabled(continueOutlet, isEnabled: false)
        }
    }
    
    @objc func buttonAction() {
        resetPassword()
    }
}

extension ResetPasswordViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do anything
    }
}
