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
    @IBOutlet weak var passwordTextField: UMHCustomTextField!
    @IBOutlet weak var verificationCodeLabel: UILabel!
    @IBOutlet weak var passwordVerificationTextField: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var termnsLabel: UILabel!
    
    var model: SignUpViewModel!
    private let coreDataManager = CoreDataManager.shared
    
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
        registerUser()
    }
    
    @IBAction func checkBoxAction(_ sender: Any) {
        isCheckBoxChecked.toggle()
    }
}

extension SignUpPasswordVerificationViewController {
    private func setupUI() {
        passwordTextField.delegate = self
        passwordVerificationTextField.delegate = self
        continueButton.isEnabled = isCheckBoxChecked
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboardAndCheck))
        view.addGestureRecognizer(tapGesture)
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
        
        // Initial State
        continueButton.isEnabled = false
        continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
    }
    
    private func updateCheckBoxAppearance() {
        if isCheckBoxChecked {
            checkBoxButton.backgroundColor = checkColor
        } else {
            checkBoxButton.backgroundColor = UIColor.clear
        }
    }
    
    private func updateContinueButtonState() {
        guard let password = passwordTextField.text, let confirmPassword = passwordVerificationTextField.text else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
            return
        }
        let passwordsMatch = password == confirmPassword && !password.isEmpty
        let checkBoxChecked = isCheckBoxChecked
        continueButton.isEnabled = passwordsMatch && checkBoxChecked
        continueButton.backgroundColor = continueButton.isEnabled ? UIColor(named: "UMHMidnightBlue") : UIColor(named: "UMHSkyBlue")
    }
    
    // MARK: - Using Firebase SDK to save data
    private func registerUser() {
        guard let password = passwordTextField.text,
              let confirmPassword = passwordVerificationTextField.text,
              password == confirmPassword else {
            return
        }
        guard let temporaryMail = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.TemporarySignUpUpKeys.signUpEmail) else { return }
        model.saveDataToModelAndUserDefaults(value: password, forKey: .password) { success in
            if success {
                self.model.firebaseManager.registerUserUsingFirebaseSDK(email: temporaryMail, password: password) { [weak self] uid, error in
                    guard let self = self else { return }
                    if let uid = uid {
                        UserDefaults.standard.setValue(uid, forKey: Constants.UserDefaultsKeys.firebaseUID)
                        self.model.firebaseManager.startListeningAuthState()
                        let localSecurityManager = LocalSecurityManager()
                        if localSecurityManager.saveUID(uid) { }
                        DispatchQueue.main.async {
                            self.model?.credentialsManager.userComesFromSignUp = true
                            self.model.credentialsManager.userCompletesTheirProfile = false
                            self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
                        }
                    } else {
                        self.navigationController?.pushViewController(ViewControllerFactory.genericErrorWhiteModal(type: .modalErrorFaill, delegate: self), animated: true)
                    }
                }
            } else {
                self.navigationController?.pushViewController(ViewControllerFactory.genericErrorWhiteModal(type: .modalErrorFaill, delegate: self), animated: true)
            }
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }
    
    @objc func dismissKeyboardAndCheck() {
        view.endEditing(true)
        updateContinueButtonState()
    }
}

extension SignUpPasswordVerificationViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        updateContinueButtonState()
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        updateContinueButtonState()
        return true
    }
}

extension SignUpPasswordVerificationViewController: GenericErrorWhiteModalDelegate {
    func tryAgainButtonTapped(_ viewController: GenericErrorWhiteModalViewController) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func supportContactAction(_ viewcontroller: GenericErrorWhiteModalViewController) {
        self.navigationController?.popViewController(animated: true)
    }
}
