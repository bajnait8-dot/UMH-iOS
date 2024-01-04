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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        let vc = ViewControllerFactory.signUpPhone
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .emailAddress
        textFieldHeight.constant = 50
        continueButton.layer.cornerRadius = 20
        labelMail.text = NSLocalizedString("signUpmailEnterMail", comment: "").localized
        textField.placeholder = NSLocalizedString("signUpmailPlaceHolder", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: "").localized, for: .normal)
    }
}

extension SignUpViewController: UITextFieldDelegate {
    
}
