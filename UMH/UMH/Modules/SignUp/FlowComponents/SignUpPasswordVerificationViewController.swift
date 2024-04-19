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
    
    private func registerUser() {
        guard let password = passwordTextField.text,
              let confirmPassword = passwordVerificationTextField.text,
              password == confirmPassword else {
            return
        }
        guard let temporaryMail = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.TemporarySignUpUpKeys.signUpEmail) else { return }
        
        let offlinePIN = NSPredicate(format: "offlinePin == %@", "")
        let coreDataObject = coreDataManager.getObject(entityName: Constants.CoreDataKeys.offlineEntityName, predicate: offlinePIN)
        let offlinePinStrings = coreDataObject.compactMap { $0.value(forKey: "offlinePin") as? String }
        self.model.saveDataToModelAndUserDefaults(value: password, forKey: .password, completion: { success in
            if success {
                self.model.uploadDataUsingAPI()
            }
        })
        model.firebaseManager.registerUser(email: temporaryMail, password: password) { [self] uid, error in
            if let uid = uid {
                if let firstOfflinePin = CredentialManager.shared.offlinePinAccess {
                    model.firebaseManager.addMobileUser(uid: uid, email: temporaryMail, password: password, offlinePin: firstOfflinePin) { success, error in
                        if success {
                            self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
                        } else {
                            self.showAlert(message: "Error! No data to insert")
                        }
                    }
                } else {
                    print("No offline pins found")
                }
            } else {
                self.showAlert(message: "Error al registrar el usuario")
            }
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }
}
