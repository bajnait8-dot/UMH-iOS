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
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var verificationCodeLabel: UILabel!
    @IBOutlet weak var verificationCodeTextField: UITextField!
    @IBOutlet weak var verificationCodeHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var termnsLabel: UILabel!
    
    var isOfflineFlow: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    
    @IBAction func continueButtonAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .welcomeCreateYourProfile), animated: true)
    }
    
    @IBAction func checkBoxAction(_ sender: Any) {
        
    }
}

extension SignUpPasswordVerificationViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .numberPad
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        verificationCodeHeightConstraint.constant = 50
        textField.isSecureTextEntry = true
        verificationCodeTextField.isSecureTextEntry = true
        checkBoxButton.layer.borderColor = UIColor(fromHex: "#1B1B3A").cgColor
        checkBoxButton.layer.borderWidth = 2.0
        checkBoxButton.layer.cornerRadius = 6.0
        checkBoxButton.layer.masksToBounds = true
        termnsLabel.text = NSLocalizedString("signUpTerms", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        if isOfflineFlow {
            superiorLabel.text = NSLocalizedString("offlineFlowCreateNewPassword", comment: "").localized
            verificationCodeLabel.text = NSLocalizedString("offlineFlowCreateNewPasswordConfirmation", comment: "").localized
        } else {
            superiorLabel.text = NSLocalizedString("signUpCreatePassword", comment: "").localized
            verificationCodeLabel.text = NSLocalizedString("signUpCreatePasswordConfirm", comment: "").localized
        }
    }
}
