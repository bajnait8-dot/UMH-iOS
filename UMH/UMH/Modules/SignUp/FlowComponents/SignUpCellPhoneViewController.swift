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
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    
    @IBAction func continueButtonAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.signUpVerificationCode, animated: true)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpCellPhoneViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .phonePad
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        superiorLabel.text = NSLocalizedString("signUpphoneEnterPhone", comment: "").localized
        textField.placeholder = NSLocalizedString("signUpphonePlaceHolder", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: "").localized, for: .normal)
    }
}
