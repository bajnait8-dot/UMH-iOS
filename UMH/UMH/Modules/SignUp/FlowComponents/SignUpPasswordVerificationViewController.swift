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
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var verificationCodeLabel: UILabel!
    @IBOutlet weak var verificationCodeTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var termnsLabel: UILabel!
    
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
        self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
    }
    
    @IBAction func checkBoxAction(_ sender: Any) {
        isCheckBoxChecked.toggle()
        print("CheckBox is checked: \(isCheckBoxChecked)")
    }
}

extension SignUpPasswordVerificationViewController {
    private func setupUI() {
        continueButton.isEnabled = isCheckBoxChecked
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .numberPad
        continueButton.layer.cornerRadius = 20
        textField.isSecureTextEntry = true
        verificationCodeTextField.isSecureTextEntry = true
        checkBoxButton.layer.borderColor = UIColor(named: "#1B1B3A")?.cgColor
        checkBoxButton.layer.borderWidth = 2.0
        checkBoxButton.layer.cornerRadius = 6.0
        checkBoxButton.layer.masksToBounds = true
        termnsLabel.text = NSLocalizedString("signUpTerms", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        superiorLabel.text = NSLocalizedString("signUpCreatePassword", comment: "").localized
        verificationCodeLabel.text = NSLocalizedString("signUpCreatePasswordConfirm", comment: "").localized
        continueButton.setTitleColor(.white, for: .disabled)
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
