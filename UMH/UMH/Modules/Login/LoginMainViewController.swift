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
        
    }
    
    @IBAction func continueAction(_ sender: Any) {
        guard let email = mailTextField.text else { return }
        guard let password = passwordTextField.text else { return }
        model.firebaseManager.signIn(email: email, password: password, completion: { success, error in
            // MARK: - Check if we don't have any errors on login, if any error succeds, I suggest to present an alert or something like thath
            if let error = error {
                print(error.localizedDescription)
            }
        })
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension LoginMainViewController {
    private func setupUI() {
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
}
